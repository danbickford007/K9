class RenameSniffsCountToKibblesCount < ActiveRecord::Migration[8.0]
  def change
    rename_column :sniffs, :count, :kibbles_count
  end
end
