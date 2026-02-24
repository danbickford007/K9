class CreateSniffs < ActiveRecord::Migration[8.0]
  def change
    create_table :sniffs, id: :uuid do |t|
      t.integer :count

      t.timestamps
    end
  end
end
