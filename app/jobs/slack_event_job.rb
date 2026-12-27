class SlackEventJob < ApplicationJob
  # 引数に含まれる質問の本文と個人のIDを、ログに残さない
  self.log_arguments = false

  HANDLERS = {
    "question" => Slack::QuestionRecorder,
    "answer" => Slack::AnswerRecorder,
    "edit" => Slack::MessageEditor,
    "delete" => Slack::MessageRemover
  }.freeze

  retry_on ActiveRecord::Deadlocked, ActiveRecord::ConnectionNotEstablished, wait: 5.seconds, attempts: 3

  def perform(operation)
    HANDLERS.fetch(operation["type"]).new.call(operation)
  end
end
