module Command
  Error = Class.new(StandardError)
  InvalidCommand = Class.new(Error)
  NoHandler = Class.new(Error)

  module Executable
    extend ActiveSupport::Concern

    included do
      include ActiveModel::Model
      include ActiveModel::Attributes
      include ActiveModel::Validations
      include EventStoreInjector
    end

    class_methods do
      def attribute(name, type = :string, **options)
        if type.is_a?(Class)
          type = {
            String => :string,
            Integer => :integer,
            Float => :float,
            DateTime => :datetime,
            Time => :datetime
          }.fetch(type, :string)
        end

        super(name, type, **options)
      end
    end
  end

  module Handler
    extend ActiveSupport::Concern

    included do
      include EventStoreInjector
      include CommandBusInjector
    end

    class_methods do
      def handles(command_class, method_name)
        handled_commands[command_class] = method_name
      end

      def handled_commands
        @handled_commands ||= {}
      end
    end

    def call(command)
      method_name = self.class.handled_commands.fetch(command.class) do
        raise NoHandler, "No handler for #{command.class.name} in #{self.class.name}"
      end
      send(method_name, command)
    end
  end
end
