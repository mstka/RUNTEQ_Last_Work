# Slackから届いたイベントを、アプリで処理する操作に変換する。
# 対象外のイベントはnilを返す。
# 戻り値はジョブとしてデータベースに一時保存されるため、保存しない返信の本文は含めない。
class Slack::EventParser
  # 通常の投稿、ファイル付きの投稿、チャンネルにも送った返信、/meの投稿
  POST_SUBTYPES = [ nil, "file_share", "thread_broadcast", "me_message" ].freeze

  def initialize(payload)
    @payload = payload
    @event = payload["event"].is_a?(Hash) ? payload["event"] : {}
  end

  def operation
    return unless target?

    case @event["subtype"]
    when *POST_SUBTYPES then post_operation
    when "message_changed" then changed_operation
    when "message_deleted" then delete_operation(@event["deleted_ts"])
    end
  end

  private

  # 許可した1組織・1チャンネルの投稿だけを受け付ける。設定がなければ何も受け付けない
  def target?
    @event["type"] == "message" && @event["channel_type"] == "channel" &&
      Slack::Config.team_id.present? && @payload["team_id"] == Slack::Config.team_id &&
      Slack::Config.channel_id.present? && @event["channel"] == Slack::Config.channel_id
  end

  def post_operation
    return if from_bot?(@event) || @event["ts"].blank?

    base = { "channel_id" => @event["channel"], "ts" => @event["ts"], "user_id" => @event["user"] }

    if reply?(@event)
      base.merge("type" => "answer", "thread_ts" => @event["thread_ts"], "urls" => Slack::MessageText.new(@event["text"]).urls)
    else
      base.merge("type" => "question", "text" => @event["text"].to_s)
    end
  end

  # 本文以外の変化（リンクのプレビュー表示など）でも届くため、変わった分だけを取り出す。
  # 変わった分だけを反映することで、管理職が訂正した内容を消さない
  def changed_operation
    message = @event["message"].to_h
    # 返信がある投稿を削除すると、message_deletedではなくこの形で届く
    return delete_operation(message["ts"]) if message["subtype"] == "tombstone"
    return if from_bot?(message) || message["ts"].blank?

    before = Slack::MessageText.new(@event.dig("previous_message", "text"))
    after = Slack::MessageText.new(message["text"])
    differences = {
      "added_mentions" => after.mentions - before.mentions, "removed_mentions" => before.mentions - after.mentions,
      "added_urls" => after.urls - before.urls, "removed_urls" => before.urls - after.urls
    }
    # 質問だけは本文も保存しているため、書き換わった本文を渡す
    differences["text"] = message["text"].to_s if !reply?(message) && message["text"] != @event.dig("previous_message", "text")
    return if differences.values.all?(&:empty?)

    { "type" => "edit", "channel_id" => @event["channel"], "ts" => message["ts"], **differences }
  end

  def delete_operation(ts)
    { "type" => "delete", "channel_id" => @event["channel"], "ts" => ts } if ts.present?
  end

  def from_bot?(message)
    message["bot_id"].present? || message["user"].blank?
  end

  def reply?(message)
    message["thread_ts"].present? && message["thread_ts"] != message["ts"]
  end
end
