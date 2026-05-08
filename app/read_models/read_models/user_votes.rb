module ReadModels
  class UserVotes
    include Handler

    subscribes_to Voting::EventUpvoted,
                  Voting::EventDownvoted,
                  Voting::EventUpvoteRemoved,
                  Voting::EventDownvoteRemoved

    class Vote < ApplicationRecord
      self.table_name = "user_votes"
    end

    def call(fact)
      event_id = fact.data.fetch(:event_id)
      user_id = fact.data.fetch(:user_id)

      case fact
      when Voting::EventUpvoted
        Vote.find_or_initialize_by(event_id: event_id, user_id: user_id).update!(vote_type: "up")
      when Voting::EventDownvoted
        Vote.find_or_initialize_by(event_id: event_id, user_id: user_id).update!(vote_type: "down")
      when Voting::EventUpvoteRemoved, Voting::EventDownvoteRemoved
        Vote.find_by(event_id: event_id, user_id: user_id)&.destroy!
      end
    end
  end
end
