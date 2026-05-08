ENV["RAILS_ENV"] ||= "test"
ENV["CLERK_SECRET_KEY"] ||= "sk_test_123"
ENV["CLERK_PUBLISHABLE_KEY"] ||= "pk_test_123"
require_relative "../config/environment"
require "rails/test_help"
require "minitest/mock"
require "mocha/minitest"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
    def sign_in_as(user_id)
      # Mocking clerk in the controller level is tricky with IntegrationTest
      # because it's a full request/response cycle.
      # We can mock it by stubbing the clerk method in ApplicationController.
      # For IntegrationTest, we might need a different approach.
    end
  end
end
