json.extract! kibble, :id, :time, :proto, :local, :remote, :state, :line, :sniff_id, :created_at, :updated_at
json.url kibble_url(kibble, format: :json)
