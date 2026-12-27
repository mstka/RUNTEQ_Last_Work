class QuestionAssignee < ApplicationRecord
  belongs_to :question
  belongs_to :member

  validates :member_id, uniqueness: { scope: :question_id }
end
