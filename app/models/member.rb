class Member < ApplicationRecord
  SLACK_USER_ID_FORMAT = /\A[UW][A-Z0-9]+\z/

  has_one :user, dependent: :destroy
  has_many :questions, foreign_key: :asker_id, inverse_of: :asker, dependent: :restrict_with_error
  has_many :question_assignees, dependent: :restrict_with_error
  has_many :answers, dependent: :restrict_with_error
  has_many :documents, foreign_key: :author_id, inverse_of: :author, dependent: :nullify

  normalizes :slack_user_id, with: ->(value) { value.strip.upcase }
  normalizes :name, with: ->(value) { value.strip }

  validates :slack_user_id, presence: true, uniqueness: true, format: { with: SLACK_USER_ID_FORMAT, allow_blank: true }
  validates :name, presence: true

  scope :by_name, -> { order(:name, :id) }

  def user_registered?
    User.exists?(member_id: id)
  end
end
