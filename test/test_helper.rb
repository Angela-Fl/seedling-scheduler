ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Clear Rack::Attack cache before each test to prevent rate limiting interference
    setup do
      Rack::Attack.cache.store.clear
    end

    # Sign-ups are closed by default (see config/application.rb). Call this in
    # tests that cover the sign-up flow itself.
    def open_signups
      Rails.configuration.x.signups_open = true
    end

    teardown do
      Rails.configuration.x.signups_open = false
    end

    # Add more helper methods to be used by all tests here...
  end
end

class ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
end
