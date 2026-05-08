require "securerandom"
require "ruby_event_store"

class Fact < RubyEventStore::Event
  def self.strict(data:, metadata: {}, event_id: SecureRandom.uuid, timestamp: Time.zone.now)
    validate_schema!(data)
    metadata[:timestamp] ||= timestamp
    new(event_id: event_id, data: data, metadata: metadata)
  end

  def self.validate_schema!(data)
    unless const_defined?(:SCHEMA)
      raise ArgumentError, "#{name} must define SCHEMA"
    end

    schema = const_get(:SCHEMA)
    unless data.is_a?(Hash)
      raise ArgumentError, "data must be a Hash"
    end

    schema.each do |key, type|
      unless data.key?(key)
        raise ArgumentError, "missing data key: #{key}"
      end

      value = data.fetch(key)
      unless value.is_a?(type)
        raise ArgumentError, "invalid type for #{key}: expected #{type}, got #{value.class}"
      end
    end

    extra = data.keys - schema.keys
    if extra.any?
      raise ArgumentError, "unexpected data keys: #{extra.join(", ")}"
    end
  end

  def stream_names
    raise NotImplementedError
  end
end
