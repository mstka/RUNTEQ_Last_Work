class Answer < ApplicationRecord
  belongs_to :question
  belongs_to :member
  has_many :answer_documents, dependent: :destroy
  has_many :documents, through: :answer_documents

  validates :answered_at, presence: true
  validates :slack_message_ts, presence: true, uniqueness: true

  # 集計対象の回答（お礼や雑談として外したものを除く）
  scope :counted, -> { where(is_excluded: false) }
end
