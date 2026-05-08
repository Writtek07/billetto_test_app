class EventController < ApplicationController
  before_action :check_user_signed_in, only: [ :upvote, :downvote ]
  def index
    @pagy, @records = pagy(:offset, Event.all.order("startdate ASC"))
    @vote_counts_by_event_id =
      if ActiveRecord::Base.connection.data_source_exists?("event_vote_counts")
        ::ReadModels::EventVoteCounts::Count
          .where(event_id: @records.map(&:id))
          .index_by(&:event_id)
      else
        {}
      end

    @user_votes_by_event_id =
      if current_user && ActiveRecord::Base.connection.data_source_exists?("user_votes")
        ::ReadModels::UserVotes::Vote
          .where(user_id: current_user.id, event_id: @records.map(&:id))
          .index_by(&:event_id)
      else
        {}
      end
  end

  def fetch
    EventJob.perform_later({ action: "fetch_data" })
    redirect_to events_path, notice: "Data fetch job started"
  end

  def upvote
    command_bus.call(
      Voting::UpvoteEvent.new(
        event_id: params[:id],
        user_id: current_user.id
      )
    )

    redirect_to events_path, notice: "Voted"
  rescue Command::Error => e
    redirect_to events_path, alert: e.message
  end

  def downvote
    command_bus.call(
      Voting::DownvoteEvent.new(
        event_id: params[:id],
        user_id: current_user.id
      )
    )

    redirect_to events_path, notice: "Voted"
  rescue Command::Error => e
    redirect_to events_path, alert: e.message
  end

  private
   def check_user_signed_in
    unless clerk&.user_id
      redirect_to user_sign_in_path and return
    end
   end
end
