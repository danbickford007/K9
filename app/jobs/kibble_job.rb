# frozen_string_literal: true

class KibbleJob < ApplicationJob
  queue_as :default

  # Saves kibble params to a new Kibble record in the background.
  # @param attrs [Hash] permitted attributes (symbol or string keys) including :sniff_id, :time, :proto, :local, :remote, :state, :line, :key
  def perform(attrs)
    attrs = attrs.to_h.symbolize_keys
    Kibble.create!(attrs)
  end
end
