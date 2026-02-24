# frozen_string_literal: true

class KibbleJob < ApplicationJob
  queue_as :default

  # Saves kibble params to a new Kibble record in the background.
  # @param kibble_params [Hash] permitted attributes including :sniff_id, :time, :proto, :local, :remote, :state, :line
  def perform(kibble_params)
    Kibble.create!(kibble_params)
  end
end
