require "rails_event_store"

Rails.configuration.event_store = RailsEventStore::Client.new(
  repository: RailsEventStoreActiveRecord::EventRepository.new(serializer: RubyEventStore::Serializers::YAML)
)

Rails.application.reloader.to_prepare do
  Rails.configuration.command_bus = CommandBus.new

  Rails.configuration.event_store.tap do |event_store|
    ApplicationSubscriptions.handlers.each do |event_class, handler_classes|
      Array(handler_classes).each do |handler_class|
        event_store.subscribe(handler_class.new, to: [ event_class ])
      end
    end
  end
end
