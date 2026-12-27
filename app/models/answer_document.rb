class AnswerDocument < ApplicationRecord
  belongs_to :answer
  belongs_to :document

  validates :document_id, uniqueness: { scope: :answer_id }
end
