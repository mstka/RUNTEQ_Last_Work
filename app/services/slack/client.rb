require "net/http"

# Slack Web APIの呼び出し。失敗しても受信処理を止めないよう、例外を出さずにnilを返す
class Slack::Client
  BASE_URL = "https://slack.com/api/"
  TIMEOUT = 5

  def user_info(user_id)
    get("users.info", user: user_id)&.fetch("user", nil)
  end

  def permalink(channel_id:, ts:)
    get("chat.getPermalink", channel: channel_id, message_ts: ts)&.fetch("permalink", nil)
  end

  private

  def get(method, **params)
    return log_failure(method, "token_not_set") if Slack::Config.bot_token.nil?

    uri = URI.join(BASE_URL, method)
    uri.query = params.to_query
    request = Net::HTTP::Get.new(uri, "Authorization" => "Bearer #{Slack::Config.bot_token}")
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: TIMEOUT, read_timeout: TIMEOUT) { |http| http.request(request) }
    body = JSON.parse(response.body)
    body["ok"] ? body : log_failure(method, body["error"])
  rescue JSON::ParserError, SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError, EOFError => error
    log_failure(method, error.class.name)
  end

  def log_failure(method, reason)
    Rails.logger.warn("Slack API #{method} failed: #{reason}")
    nil
  end
end
