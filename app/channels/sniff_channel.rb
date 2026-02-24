# frozen_string_literal: true

class SniffChannel < ApplicationCable::Channel
  def subscribed
    stream_from "sniff"
    NetworkSnifferService.ensure_running
  end

  def unsubscribed
    # Stop is optional; the sniffer thread can keep running for other subscribers
  end
end
