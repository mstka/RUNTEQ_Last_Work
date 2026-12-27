# Slackから取り込んだ試行データ
class TrialData
  MODELS = [ AnswerDocument, QuestionAssignee, Answer, Question, Document, User, Member, Topic ].freeze

  def self.counts
    MODELS.to_h { |model| [ model.model_name.human, model.count ] }
  end

  def self.delete_all
    ApplicationRecord.transaction do
      # 処理待ちのジョブが残っていると、削除後にデータが作られてしまう
      SolidQueue::Job.where(class_name: "SlackEventJob").destroy_all
      MODELS.each(&:delete_all)
    end
  end
end
