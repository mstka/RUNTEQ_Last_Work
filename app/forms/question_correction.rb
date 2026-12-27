# 質問情報編集の画面で、管理職が直した内容をまとめて保存する
class QuestionCorrection
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :assignee_ids, default: -> { [] }
  attribute :answerer_ids, default: -> { {} }

  attr_accessor :question

  def save!
    Question.transaction do
      question.update!(assignees: Member.where(id: assignee_ids))
      update_answerers
    end
  end

  private

  # answerer_ids: { 回答のID => 回答者のメンバーID }
  def update_answerers
    question.answers.each do |answer|
      member_id = answerer_ids[answer.id.to_s]
      answer.update!(member: Member.find(member_id)) if member_id.present?
    end
  end
end
