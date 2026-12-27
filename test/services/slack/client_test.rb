require "test_helper"
require "net/http"

class Slack::ClientTest < ActiveSupport::TestCase
  include SlackHelper

  setup { ENV["SLACK_BOT_TOKEN"] = "xoxb-test" }

  test "成功した応答から必要な値を返す" do
    stub_http(->(*) { response({ ok: true, user: { real_name: "田中 聡" } }.to_json) }) do
      assert_equal "田中 聡", Slack::Client.new.user_info("U0001")["real_name"]
    end
  end

  test "APIのエラー、壊れた応答、通信の失敗ではnilを返す" do
    [ ->(*) { response({ ok: false, error: "ratelimited" }.to_json) }, ->(*) { response("<html>") },
      ->(*) { raise Net::OpenTimeout }, ->(*) { raise SocketError } ].each do |behavior|
      stub_http(behavior) { assert_nil Slack::Client.new.permalink(channel_id: "C0001", ts: "1.0") }
    end
  end

  test "トークンがなければ通信しない" do
    ENV["SLACK_BOT_TOKEN"] = nil

    stub_http(->(*) { flunk "通信してはいけない" }) { assert_nil Slack::Client.new.user_info("U0001") }
  end

  private

  def response(body) = Struct.new(:body).new(body)

  def stub_http(behavior)
    original = Net::HTTP.method(:start)
    Net::HTTP.define_singleton_method(:start) { |*, **| behavior.call }
    yield
  ensure
    Net::HTTP.define_singleton_method(:start, original)
  end
end
