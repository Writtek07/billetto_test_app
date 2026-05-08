class EventService < ExternalApiService
  BASE_URL = "https://billetto.dk/api/v3/"
  HEADERS = {
    "Content-Type" => "application/json",
    "Api-Keypair" => ENV["BILLETO_API_KEYPAIR"]
  }.freeze

  def get_events_from_api(url)
    url = url.present? ? url : BASE_URL + "public/events?limit=100"
    initialize(url: url, headers: HEADERS)
    response = call
    if response[:status] == "success"
      response[:data]
    else
      nil
    end
  end

  def ingest_data(events)
    return if events.blank?
    events.each do |event|
      begin
        ev = Event.create!(parameterize_event(event))
      rescue ActiveRecord::RecordNotUnique
        Rails.logger.error("Event =#{event} already exists")
        ev = nil
      rescue => er
        Rails.logger.error(er.message)
        ev = nil
      end
      if ev.present?
        categorizations, location = get_associated_data(event)

        ev.create_categorization!(categorizations)
        ev.create_location!(location)
      end
    end
  end


  private

  def parameterize_event(event)
    return if event.blank?
    ev = event.reject { |k, v| [ "id", "minimum_price", "organiser", "categorization", "location", "organization", "headliners" ].include?(k) }
    ev.merge!({
      external_id: event["id"],
      event_organizer_id: event["organiser"]["id"],
      event_organizer_name: event["organiser"]["name"],
      minimum_price_in_cents: event["minimum_price"]["amount_in_cents"],
      minimum_price_currency: event["minimum_price"]["currency"],
      event_organization_id: event["organization"]["id"],
      event_organization_domain: event["organization"]["domain"],
      headliner_data: event["headliners"]["data"]
    })
    ev.symbolize_keys
  end

  def get_associated_data(event)
    return if event.blank?
    categorizations, location = {}, {}
    categorizations = event["categorization"].reject { |k, v| k.to_s == "type" }
    categorizations.merge!({ event_type: event["categorization"]["type"] }).symbolize_keys

    location = event["location"].reject { |k, v| k.to_s == "coordinates" }
    location.merge!({
      latitude: event["location"]["coordinates"]["latitude"],
      longitude: event["location"]["coordinates"]["longitude"]
    }).symbolize_keys

    [ categorizations, location ]
  end
end
