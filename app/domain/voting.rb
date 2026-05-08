module Voting
  def self.subscriptions
    [
      ::ReadModels::EventVoteCounts,
      ::ReadModels::UserVotes
    ].map(&:subscriptions).reduce(&:merge)
  end

  class EventUpvoted < Fact
    SCHEMA = {
      event_id: Integer,
      user_id: String
    }.freeze

    def stream_names
      [
        "Event$#{data.fetch(:event_id)}",
        "User$#{data.fetch(:user_id)}"
      ]
    end
  end

  class EventDownvoted < Fact
    SCHEMA = {
      event_id: Integer,
      user_id: String
    }.freeze

    def stream_names
      [
        "Event$#{data.fetch(:event_id)}",
        "User$#{data.fetch(:user_id)}"
      ]
    end
  end

  class EventUpvoteRemoved < Fact
    SCHEMA = {
      event_id: Integer,
      user_id: String
    }.freeze

    def stream_names
      [
        "Event$#{data.fetch(:event_id)}",
        "User$#{data.fetch(:user_id)}"
      ]
    end
  end

  class EventDownvoteRemoved < Fact
    SCHEMA = {
      event_id: Integer,
      user_id: String
    }.freeze

    def stream_names
      [
        "Event$#{data.fetch(:event_id)}",
        "User$#{data.fetch(:user_id)}"
      ]
    end
  end
end
