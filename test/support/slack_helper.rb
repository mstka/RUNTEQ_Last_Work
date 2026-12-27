module SlackHelper
  SLACK_ENV = {
    "SLACK_SIGNING_SECRET" => "test-signing-secret", "SLACK_BOT_TOKEN" => nil,
    "SLACK_TEAM_ID" => "T0001", "SLACK_CHANNEL_ID" => "C0001"
  }.freeze

  # Slack Web APIの代わり。namesにないIDは取得に失敗したものとして扱う
  class FakeClient
    attr_reader :names

    def initialize(names = {}, bots: [])
      @names = names
      @bots = bots
    end

    def user_info(id)
      return { "is_bot" => true, "real_name" => "Bot" } if @bots.include?(id)

      { "real_name" => names[id] } if names.key?(id)
    end

    def permalink(channel_id:, ts:)
      "https://example.slack.com/archives/#{channel_id}/p#{ts.delete('.')}"
    end
  end

  def self.included(base)
    base.setup do
      @original_env = ENV.to_h.slice(*SLACK_ENV.keys)
      ENV.update(SLACK_ENV)
    end
    base.teardown { SLACK_ENV.each_key { |key| ENV[key] = @original_env[key] } }
  end

  def payload_for(event, event_id: "Ev#{SecureRandom.hex(4)}", team_id: "T0001")
    { "type" => "event_callback", "team_id" => team_id, "event_id" => event_id,
      "event" => { "type" => "message", "channel" => "C0001", "channel_type" => "channel" }.merge(event) }
  end

  def post_slack(payload, secret: SLACK_ENV["SLACK_SIGNING_SECRET"], timestamp: Time.current.to_i)
    body = payload.is_a?(String) ? payload : payload.to_json
    signature = "v0=#{OpenSSL::HMAC.hexdigest("SHA256", secret, "v0:#{timestamp}:#{body}")}"
    post slack_events_path, params: body, headers: {
      "Content-Type" => "application/json", "X-Slack-Request-Timestamp" => timestamp.to_s, "X-Slack-Signature" => signature
    }
  end

  def with_slack_client(client)
    original = Slack::Client.method(:new)
    Slack::Client.define_singleton_method(:new) { client }
    yield
  ensure
    Slack::Client.define_singleton_method(:new, original)
  end
end
