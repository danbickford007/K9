# frozen_string_literal: true

# Monitors network connections via netstat/lsof and broadcasts new activity
# to the SniffChannel. Runs in a background thread when clients are subscribed.
class NetworkSnifferService
  STREAM = "sniff"
  POLL_INTERVAL = 1.5

  class << self
    def ensure_running
      @mutex ||= Mutex.new
      @mutex.synchronize do
        return if @thread&.alive?

        @thread = Thread.new { run }
        @thread.abort_on_exception = true
      end
    end

    def run
      seen = Set.new
      initial = true
      loop do
        entries = capture_connections
        entries.each do |entry|
          key = entry[:key]
          next if seen.include?(key)

          seen.add(key)
          broadcast(entry) unless initial
        end
        initial = false
        # Prune old entries so we don't grow forever (re-seen after disconnect)
        seen = Set.new(entries.map { |e| e[:key] }) if seen.size > 500
        sleep POLL_INTERVAL
      end
    end

    def broadcast(entry)
      ActionCable.server.broadcast(STREAM, {
        time: Time.current.iso8601(3),
        proto: entry[:proto],
        local: entry[:local],
        remote: entry[:remote],
        state: entry[:state],
        line: entry[:line]
      })
    end

    def capture_connections
      lines = raw_connection_lines
      lines.filter_map { |line| parse_line(line) }.compact
    end

    def raw_connection_lines
      if RbConfig::CONFIG["host_os"].match?(/linux/i)
        `ss -tan 2>/dev/null`.lines
      else
        # macOS, BSD: netstat -an
        `netstat -an 2>/dev/null`.lines
      end
    rescue StandardError
      []
    end

    def parse_line(line)
      line = line.strip
      return nil if line.empty? || line.start_with?("Proto", "Active", "Passive", "dropped")

      # netstat -an (macOS): "tcp4  0  0  192.168.1.1.52341  93.184.216.34.443  ESTABLISHED"
      # netstat -an (macOS): "tcp6  0  0  *.8080  *.*  LISTEN"
      # ss -tan (Linux): "ESTAB  0  0  192.168.1.1:52341  93.184.216.34:443"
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
      key = "#{proto} #{local} #{remote}"
      {
        key: key,
        proto: proto,
        local: local,
        remote: remote,
        state: state,
        line: line
      }
    end

    def parse_ss_line(line)
      # ESTAB  0  0  192.168.1.1:52341  93.184.216.34:443
      parts = line.split(/\s+/, 5)
      return nil if parts.size < 5

      state = parts[0]
      local = parts[3]
      remote = parts[4]
      key = "tcp #{local} #{remote}"
      {
        key: key,
        proto: "tcp",
        local: local,
        remote: remote,
        state: state,
        line: line
      }
    end
  end
end
