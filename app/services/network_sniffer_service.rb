# frozen_string_literal: true

# Monitors network activity: prefers packet capture (tcpdump) to see all traffic
# on the network segment; falls back to host-only connections (netstat/ss) if
# tcpdump is unavailable or lacks permission. Broadcasts to SniffChannel.
#
# Note: On a switched network, the host only receives packets to/from itself
# and broadcasts unless you use port mirroring (SPAN) or run on a gateway.
# Requires root/sudo for packet capture on most systems.
class NetworkSnifferService
  STREAM = "sniff"
  POLL_INTERVAL = 1.5

  class << self
    def ensure_running
      @mutex ||= Mutex.new
      @subscriber_mutex ||= Mutex.new
      @mutex.synchronize do
        return if @thread&.alive?

        @stop_requested = false
        @thread = Thread.new { run }
        @thread.abort_on_exception = true
      end
    end

    def register_subscriber
      @subscriber_mutex ||= Mutex.new
      @subscriber_mutex.synchronize { @sniff_subscriber_count = (@sniff_subscriber_count || 0) + 1 }
    end

    def unregister_subscriber
      @subscriber_mutex ||= Mutex.new
      @subscriber_mutex.synchronize do
        @sniff_subscriber_count = [ (@sniff_subscriber_count || 0) - 1, 0 ].max
        stop if @sniff_subscriber_count.zero?
      end
    end

    def stop
      @mutex ||= Mutex.new
      @mutex.synchronize do
        @stop_requested = true
        if @capture_io && !@capture_io.closed?
          begin
            @capture_io.close
          rescue IOError, Errno::EBADF
            nil
          end
        end
        @capture_io = nil
        @thread = nil
      end
    end

    def run
      if capture_network_packets?
        run_packet_capture
      else
        run_host_connections
      end
    end

    # Try to run tcpdump for network-wide packet visibility
    def capture_network_packets?
      return @capture_network if defined?(@capture_network)

      @capture_network = system("which tcpdump >/dev/null 2>&1")
    end

    def run_packet_capture
      # -i any: all interfaces (Linux/macOS). -l: line buffered; -n: no DNS.
      # Requires root/sudo to capture packets. Set SNIFF_INTERFACE to override (e.g. en0).
      interface = ENV.fetch("SNIFF_INTERFACE", "any")
      cmd = "tcpdump -i #{interface} -l -n 2>/dev/null"
      IO.popen(cmd) do |io|
        @capture_io = io
        io.each_line do |line|
          break if @stop_requested
          entry = parse_tcpdump_line(line)
          broadcast(entry) if entry
        end
      end
      # If tcpdump exits (e.g. permission denied), fall back to host-only
      run_host_connections unless @stop_requested
    rescue Errno::EPERM, Errno::EACCES
      run_host_connections unless @stop_requested
    rescue IOError, Errno::EBADF
      # IO closed by stop()
    rescue StandardError
      run_host_connections unless @stop_requested
    ensure
      @capture_io = nil
    end

    # tcpdump line examples:
    # 12:34:56.123456 IP 192.168.1.1.52341 > 93.184.216.34.443: Flags [S], seq 123, ...
    # 12:34:56.123456 ARP, Request who-has 192.168.1.1 tell 192.168.68.1, length 46
    # 12:34:56.123456 IP6 fe80::1.12345 > fe80::2.443: ...
    def parse_tcpdump_line(line)
      line = line.strip
      return nil if line.empty?

      # IP/IP6 packet: timestamp PROTO src > dst: ...
      if line =~ /\A(\d{2}:\d{2}:\d{2}\.\d+)\s+(IP6?)\s+([^\s>]+)\s+>\s+([^\s:]+):?(.*)\z/
        time_str = Regexp.last_match(1)
        proto = Regexp.last_match(2).downcase
        src = Regexp.last_match(3).strip
        dst = Regexp.last_match(4).strip
        rest = Regexp.last_match(5).to_s.strip
        flags = rest[/\bFlags\s+\[([^\]]+)\]/] ? Regexp.last_match(1) : (rest.empty? ? "" : rest[0..40])
        return {
          key: "#{proto} #{src} #{dst} #{time_str}",
          proto: proto,
          local: src,
          remote: dst,
          state: flags,
          line: line[0..200]
        }
      end

      # ARP
      if line =~ /\A(\d{2}:\d{2}:\d{2}\.\d+)\s+ARP[,\s]+(.+)\z/
        return {
          key: "arp #{Regexp.last_match(2)} #{Regexp.last_match(1)}",
          proto: "arp",
          local: "-",
          remote: Regexp.last_match(2).strip[0..60],
          state: "ARP",
          line: line[0..200]
        }
      end

      # Other (ICMP, etc.): still broadcast a summary
      if line =~ /\A(\d{2}:\d{2}:\d{2}\.\d+)\s+(\S+)\s+(.+)\z/
        return {
          key: "other #{Regexp.last_match(3)} #{Regexp.last_match(1)}",
          proto: Regexp.last_match(2).downcase,
          local: "-",
          remote: Regexp.last_match(3).strip[0..60],
          state: "-",
          line: line[0..200]
        }
      end

      nil
    end

    def run_host_connections
      seen = Set.new
      initial = true
      until @stop_requested
        entries = capture_connections
        entries.each do |entry|
          key = entry[:key]
          next if seen.include?(key)

          seen.add(key)
          broadcast(entry) unless initial
        end
        initial = false
        seen = Set.new(entries.map { |e| e[:key] }) if seen.size > 500
        (POLL_INTERVAL * 10).to_i.times { break if @stop_requested; sleep 0.1 }
      end
    end

    def broadcast(entry)
      ActionCable.server.broadcast(STREAM, {
        time: Time.current.iso8601(3),
        key: entry[:key],
        proto: entry[:proto],
        local: entry[:local],
        remote: entry[:remote],
        state: entry[:state],
        line: entry[:line]
      })
    end

    def capture_connections
      lines = raw_connection_lines
      lines.filter_map { |line| parse_connection_line(line) }.compact
    end

    def raw_connection_lines
      if RbConfig::CONFIG["host_os"].match?(/linux/i)
        `ss -tan 2>/dev/null`.lines
      else
        `netstat -an 2>/dev/null`.lines
      end
    rescue StandardError
      []
    end

    def parse_connection_line(line)
      line = line.strip
      return nil if line.empty? || line.start_with?("Proto", "Active", "Passive", "dropped")

      if line.start_with?("tcp", "udp")
        parse_netstat_line(line)
      elsif line.match?(/^(ESTAB|LISTEN|TIME-WAIT|SYN-SENT|CLOSE-WAIT)/)
        parse_ss_line(line)
      else
        nil
      end
    end

    def parse_netstat_line(line)
      parts = line.split(/\s+/, 6)
      return nil if parts.size < 5

      proto = parts[0]
      local = parts[3]
      remote = parts[4]
      state = (parts[5] || "-").strip
      {
        key: "#{proto} #{local} #{remote}",
        proto: proto,
        local: local,
        remote: remote,
        state: state,
        line: line
      }
    end

    def parse_ss_line(line)
      parts = line.split(/\s+/, 5)
      return nil if parts.size < 5

      state = parts[0]
      local = parts[3]
      remote = parts[4]
      {
        key: "tcp #{local} #{remote}",
        proto: "tcp",
        local: local,
        remote: remote,
        state: state,
        line: line
      }
    end
  end
end
