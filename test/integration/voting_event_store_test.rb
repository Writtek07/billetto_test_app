require "test_helper"

class VotingEventStoreTest < ActiveSupport::TestCase
  include CommandBusInjector

  setup do
    @event = events(:one)
    @user_id = "user_123"
    @event_store = Rails.configuration.event_store
  end

  test "upvoting an event publishes an event and updates the count and user vote" do
    assert_difference -> { ReadModels::EventVoteCounts::Count.find_by(event_id: @event.id)&.upvotes.to_i }, 1 do
      assert_difference -> { ReadModels::UserVotes::Vote.count }, 1 do
        command_bus.call(
          Voting::UpvoteEvent.new(
            event_id: @event.id,
            user_id: @user_id
          )
        )
      end
    end

    # Verify user vote
    user_vote = ReadModels::UserVotes::Vote.find_by(event_id: @event.id, user_id: @user_id)
    assert_not_nil user_vote
    assert_equal "up", user_vote.vote_type

    # Verify event store
    events = @event_store.read.stream("Event$#{@event.id}").to_a
    assert_equal 1, events.count
    assert_instance_of Voting::EventUpvoted, events.first
    assert_equal @event.id, events.first.data[:event_id]
    assert_equal @user_id, events.first.data[:user_id]
  end

  test "downvoting an event publishes an event and updates the count" do
    assert_difference -> { ReadModels::EventVoteCounts::Count.find_by(event_id: @event.id)&.downvotes.to_i }, 1 do
      command_bus.call(
        Voting::DownvoteEvent.new(
          event_id: @event.id,
          user_id: @user_id
        )
      )
    end

    # Verify event store
    events = @event_store.read.stream("Event$#{@event.id}").to_a
    assert_equal 1, events.count
    assert_instance_of Voting::EventDownvoted, events.first
    assert_equal @event.id, events.first.data[:event_id]
    assert_equal @user_id, events.first.data[:user_id]
  end

  test "voting multiple times by same user updates the count correctly (unique voting)" do
    # First upvote
    command_bus.call(Voting::UpvoteEvent.new(event_id: @event.id, user_id: @user_id))
    record = ReadModels::EventVoteCounts::Count.find_by(event_id: @event.id)
    assert_equal 1, record.upvotes
    assert_equal 0, record.downvotes

    # Second upvote by same user (should do nothing)
    command_bus.call(Voting::UpvoteEvent.new(event_id: @event.id, user_id: @user_id))
    record.reload
    assert_equal 1, record.upvotes
    assert_equal 0, record.downvotes

    # Switch to downvote
    command_bus.call(Voting::DownvoteEvent.new(event_id: @event.id, user_id: @user_id))
    record.reload
    assert_equal 0, record.upvotes
    assert_equal 1, record.downvotes

    # Switch back to upvote
    command_bus.call(Voting::UpvoteEvent.new(event_id: @event.id, user_id: @user_id))
    record.reload
    assert_equal 1, record.upvotes
    assert_equal 0, record.downvotes
  end
end
