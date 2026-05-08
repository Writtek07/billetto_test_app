module Voting
  class UpvoteEvent
    include Command::Executable

    attribute :event_id, :integer
    attribute :user_id, :string

    validates :event_id, :user_id, presence: true

    def call
      current_vote = ::ReadModels::UserVotes::Vote.find_by(event_id: event_id, user_id: user_id)

      if current_vote&.vote_type == "up"
        # Already upvoted, do nothing or you could raise an error
        return
      end

      if current_vote&.vote_type == "down"
        # Remove downvote first
        publish_fact(
          EventDownvoteRemoved.strict(
            data: {
              event_id: event_id,
              user_id: user_id
            }
          )
        )
      end

      fact = EventUpvoted.strict(
        data: {
          event_id: event_id,
          user_id: user_id
        }
      )

      publish_fact(fact)
    end

    private

    def publish_fact(fact)
      streams = fact.stream_names
      event_store.publish(fact, stream_name: streams.first)

      streams.drop(1).each do |stream|
        event_store.link(fact.event_id, stream_name: stream)
      end
    end
  end
end
