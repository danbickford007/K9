# frozen_string_literal: true

class SniffChannel < ApplicationCable::Channel
  def subscribed
    stream_from "sniff"
    NetworkSnifferService.register_subscriber
    NetworkSnifferService.ensure_running
  end

  def unsubscribed
    NetworkSnifferService.unregister_subscriber
  end
end
