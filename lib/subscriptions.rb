class Subscriptions < Hash
  def merge(other)
    dup.tap do |merged|
      other.each do |event_class, handlers|
        merged[event_class] = Array(merged[event_class]) + Array(handlers)
      end
    end
  end
end
