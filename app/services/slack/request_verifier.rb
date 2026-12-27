# リクエストがSlackから送られたものかを、署名とタイムスタンプで確認する
# https://docs.slack.dev/authentication/verifying-requests-from-slack/
class Slack::RequestVerifier
  TOLERANCE = 5.minutes

  def initialize(body:, timestamp:, signature:, secret: Slack::Config.signing_secret)
    @body = body
    @timestamp = timestamp.to_s
    @signature = signature.to_s
    @secret = secret
  end

  def valid?
    @secret.present? && fresh? && ActiveSupport::SecurityUtils.secure_compare(expected_signature, @signature)
  end

  private

  # 盗み見た古いリクエストの再送を防ぐ
  def fresh?
    @timestamp.match?(/\A\d+\z/) && (Time.current.to_i - @timestamp.to_i).abs <= TOLERANCE
  end

  def expected_signature
    "v0=#{OpenSSL::HMAC.hexdigest("SHA256", @secret, "v0:#{@timestamp}:#{@body}")}"
  end
end
