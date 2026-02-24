class CreateKibbles < ActiveRecord::Migration[8.0]
  def change
    create_table :kibbles do |t|
      t.datetime :time
      t.text :proto
      t.text :local
      t.text :remote
      t.text :state
      t.text :line
      t.uuid :sniff_id

      t.timestamps
    end
  end
end
