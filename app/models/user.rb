class User < ApplicationRecord
  PASSWORD_MIN_LENGTH = 8

  belongs_to :member

  has_secure_password

  validates :member_id, uniqueness: true
  validates :password, length: { minimum: PASSWORD_MIN_LENGTH }, allow_nil: true

  delegate :name, :slack_user_id, to: :member

  def self.find_by_slack_user_id(slack_user_id)
    joins(:member).find_by(members: { slack_user_id: Member.normalize_value_for(:slack_user_id, slack_user_id.to_s) })
  end
end
