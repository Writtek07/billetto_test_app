module Handler
  def self.async(queue:)
    Module.new do
      extend ActiveSupport::Concern
      include Handler
    end
  end

  def self.included(base)
    base.extend(ClassMethods)
  end

  module ClassMethods
    def subscribes_to(*event_classes)
      @subscribed_events = event_classes.flatten
    end

    def subscribed_events
      @subscribed_events || []
    end

    def subscriptions
      Subscriptions.new.tap do |subs|
        subscribed_events.each do |event_class|
          subs[event_class] = [self]
        end
      end
    end
  end
end
