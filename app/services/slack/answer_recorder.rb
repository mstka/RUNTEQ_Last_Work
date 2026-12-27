# スレッドの返信を回答として保存し、貼られた資料リンクを紐づける
class Slack::AnswerRecorder
  def initialize(resolver: Slack::MemberResolver.new)
    @resolver = resolver
  end

  def call(operation)
    question = Question.find_by(slack_channel_id: operation["channel_id"], slack_message_ts: operation["thread_ts"])
    return if question.nil? || Answer.exists?(slack_message_ts: operation["ts"])

    member = @resolver.call(operation["user_id"])
    return if member.nil?

    Answer.transaction do
      # 質問者本人の返信は、お礼や補足とみなして最初から集計の対象外にする
      answer = question.answers.create!(
        member: member, slack_message_ts: operation["ts"], is_excluded: member == question.asker,
        answered_at: Slack::Timestamp.to_time(operation["ts"])
      )
      Slack::DocumentLinker.new(answer).add(operation["urls"])
    end
  end
end
