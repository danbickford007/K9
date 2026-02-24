class Sniff < ApplicationRecord
  has_many :kibbles, dependent: :destroy
end
