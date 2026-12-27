# Slack Events APIの受信口。3秒以内に応答する必要があるため、保存はジョブに任せる
class Slack::EventsController < ActionController::API
  before_action :verify_signature

  def create
    payload = JSON.parse(request.raw_post)
    return render(json: { challenge: payload["challenge"] }) if payload["type"] == "url_verification"

    enqueue(payload) if payload["type"] == "event_callback"
    head :ok
  rescue JSON::ParserError
    head :bad_request
  end

  private

  def verify_signature
    verifier = Slack::RequestVerifier.new(
      body: request.raw_post,
      timestamp: request.headers["X-Slack-Request-Timestamp"],
      signature: request.headers["X-Slack-Signature"]
    )
    head :unauthorized unless verifier.valid?
  end

  def enqueue(payload)
    operation = Slack::EventParser.new(payload).operation
    return if operation.nil?

    Slack::EventDeduplicator.new(payload["event_id"]).once { SlackEventJob.perform_later(operation) }
  end
end
