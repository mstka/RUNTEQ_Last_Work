module Slack::AnswerFinder
  module_function

  def call(operation)
    Answer.joins(:question).find_by(slack_message_ts: operation["ts"], questions: { slack_channel_id: operation["channel_id"] })
  end
end
