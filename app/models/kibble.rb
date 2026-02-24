class Kibble < ApplicationRecord
  belongs_to :sniff

  counter_culture :sniff, column_name: :kibbles_count
end
