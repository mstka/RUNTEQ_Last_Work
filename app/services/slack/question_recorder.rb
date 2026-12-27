# スレッドの最初の投稿を、本文と一緒に質問として保存し、メンションされた人を指名先にする
class Slack::QuestionRecorder
  def initialize(resolver: Slack::MemberResolver.new, client: Slack::Client.new)
    @resolver = resolver
    @client = client
  end

  def call(operation)
    ts = operation["ts"]
    return if Question.exists?(slack_message_ts: ts)

    asker = @resolver.call(operation["user_id"])
    return if asker.nil?

    text = Slack::MessageText.new(operation["text"])
    mentioned = text.mentions.index_with { |id| @resolver.call(id) }.compact
    permalink = @client.permalink(channel_id: operation["channel_id"], ts: ts)

    Question.create!(
      asker: asker, assignees: mentioned.values.uniq - [ asker ], content: text.to_plain(mentioned.transform_values(&:name)),
      slack_channel_id: operation["channel_id"], slack_message_ts: ts, slack_permalink: permalink,
      asked_at: Slack::Timestamp.to_time(ts)
    )
  end
end
