module ReadModels
  class EventVoteCounts
    include Handler

    subscribes_to Voting::EventUpvoted,
                  Voting::EventDownvoted,
                  Voting::EventUpvoteRemoved,
                  Voting::EventDownvoteRemoved

    class Count < ApplicationRecord
      self.table_name = "event_vote_counts"
    end

    def call(fact)
      event_id = fact.data.fetch(:event_id)

      ApplicationRecord.transaction do
        Count.find_or_initialize_by(event_id: event_id).lock!.tap do |record|
          record.upvotes ||= 0
          record.downvotes ||= 0

          case fact
          when Voting::EventUpvoted
            record.upvotes += 1
          when Voting::EventDownvoted
            record.downvotes += 1
          when Voting::EventUpvoteRemoved
            record.upvotes -= 1
          when Voting::EventDownvoteRemoved
            record.downvotes -= 1
          end

          record.save!
        end
      end
    end
  end
end
