require "simplecov"
SimpleCov.start "rails" do
  enable_coverage :branch
end

ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
Rails.root.glob("test/support/**/*.rb").each { |file| require file }

module ActiveSupport
  class TestCase
    include FactoryBot::Syntax::Methods

    parallelize(workers: :number_of_processors)

    # ログイン回数の制限や受信済みイベントの記録を、テストの間で持ち越さない
    setup { Rails.cache.clear }
  end
end

class ActionDispatch::IntegrationTest
  include AuthenticationHelper
end
