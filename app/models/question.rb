class Question < ApplicationRecord
  belongs_to :asker, class_name: "Member"
  belongs_to :topic, optional: true
  has_many :question_assignees, dependent: :destroy
  has_many :assignees, through: :question_assignees, source: :member
  has_many :answers, -> { order(:answered_at, :id) }, dependent: :destroy, inverse_of: :question

  validates :slack_channel_id, :asked_at, presence: true
  validates :slack_message_ts, presence: true, uniqueness: true

  scope :recent, -> { order(asked_at: :desc, id: :desc) }
  scope :with_people, -> { preload(:asker, :assignees, answers: :member) }
  scope :with_documents, -> { with_people.preload(answers: { documents: :author }) }

  # 読み込み済みのanswersから選び、一覧でのN+1を避ける
  def counted_answers
    answers.reject(&:is_excluded?)
  end

  def answerers
    counted_answers.map(&:member).uniq
  end
end
