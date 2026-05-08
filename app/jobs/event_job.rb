class EventJob < ApplicationJob
  include Sidekiq::Job
  queue_as :default
  sidekiq_options retry: 0, backtrace: true

  def perform(args)
    action = args[:action] || ""
    if action.present?
      self.send(action, args)
    else
      raise "Action is required"
    end
  end

  private

  def fetch_data(args)
    url = args[:url] || ""
    event_response = EventService.new.get_events_from_api(url)
    if event_response.present?
      EventService.new.ingest_data(event_response["data"])
      if event_response["has_more"] == true
        # EventJob.set(wait: 30.seconds).perform_later(args.to_h.merge({ url: event_response["next_url"] }).as_json)
      end
    else
      raise "Failed to fetch events from API"
    end
  end
end
