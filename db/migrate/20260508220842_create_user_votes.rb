class CreateUserVotes < ActiveRecord::Migration[7.2]
  def change
    create_table :user_votes do |t|
      t.string :user_id
      t.integer :event_id
      t.string :vote_type

      t.timestamps
    end
  end
end
