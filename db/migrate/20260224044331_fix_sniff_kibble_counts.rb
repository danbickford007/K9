class FixSniffKibbleCounts < ActiveRecord::Migration[8.0]
  def up
    Kibble.counter_culture_fix_counts
  end

  def down
    # Counts are derived; no reversible fix
  end
end
