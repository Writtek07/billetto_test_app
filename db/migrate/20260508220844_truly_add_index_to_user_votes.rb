class TrulyAddIndexToUserVotes < ActiveRecord::Migration[7.2]
  def change
    add_index :user_votes, [:user_id, :event_id], unique: true
  end
end
