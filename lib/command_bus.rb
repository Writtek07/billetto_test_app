class CommandBus
  def initialize(handler_instances: {})
    @handler_instances = handler_instances
  end

  def call(command)
    unless command.respond_to?(:valid?) && command.respond_to?(:errors)
      raise Command::InvalidCommand, "Command must include validations"
    end

    unless command.valid?
      raise Command::InvalidCommand, command.errors.full_messages.join(", ")
    end

    ApplicationRecord.transaction do
      dispatch(command)
    end
  end

  private

  attr_reader :handler_instances

  def dispatch(command)
    if command.respond_to?(:call)
      command.call
      return
    end

    handler = handler_instances.fetch(command.class) do
      raise Command::NoHandler, "No handler registered for #{command.class.name}"
    end

    handler.call(command)
  end
end
