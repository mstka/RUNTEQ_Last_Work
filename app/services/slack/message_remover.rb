# Slackで削除された投稿の記録を消す。質問なら回答と指名先も、返信ならその回答だけを消す
class Slack::MessageRemover
  def call(operation)
    question = Question.find_by(slack_channel_id: operation["channel_id"], slack_message_ts: operation["ts"])
    (question || Slack::AnswerFinder.call(operation))&.destroy!
  end
end
