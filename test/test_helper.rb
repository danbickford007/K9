ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

# Rails 8.0.x LineFiltering defines run(reporter, options) but Minitest 6 calls run(klass, method_name, reporter).
# Patch to use Minitest 6's signature so tests run. See rails/rails main for the proper MT6 fix.
if Minitest::VERSION.start_with?("6")
  Rails::LineFiltering.module_eval do
    def run(klass, method_name, reporter)
      super
    end
  end
end

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
