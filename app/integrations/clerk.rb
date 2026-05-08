module ClerkAuth
  class Error < StandardError; end

  class Adapter
    def initialize(secret_key:, publishable_key:)
      @secret_key = secret_key
      @publishable_key = publishable_key
    end

    attr_reader :secret_key, :publishable_key
  end
end
