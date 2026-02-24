class AddKeyToKibbles < ActiveRecord::Migration[8.0]
  def change
    add_column :kibbles, :key, :text
  end
end
