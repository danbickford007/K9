json.extract! kibble, :id, :time, :key, :proto, :local, :remote, :state, :line, :sniff_id, :created_at, :updated_at
json.url sniff_kibble_url(kibble.sniff, kibble, format: :json)
