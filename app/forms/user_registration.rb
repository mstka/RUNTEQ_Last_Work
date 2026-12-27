# 登録画面の入力から、Slackメンバーと利用者をまとめて作る
class UserRegistration
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :name, :string
  attribute :slack_user_id, :string
  attribute :password, :string
  attribute :password_confirmation, :string

  attr_reader :user

  def save
    @user = User.new(member: find_or_build_member, password: password, password_confirmation: password_confirmation.to_s)
    return false unless valid_records?

    user.save!
    true
  rescue ActiveRecord::RecordNotUnique
    errors.add(:slack_user_id, :taken)
    false
  end

  private

  # 登録前に誰でも送信できる画面なので、取り込み済みのメンバーの氏名は書き換えない
  def find_or_build_member
    Member.find_by(slack_user_id: slack_user_id.to_s) || Member.new(slack_user_id: slack_user_id.to_s, name: name.to_s)
  end

  def valid_records?
    errors.add(:name, :blank) if name.blank?
    user.member.valid?
    errors.merge!(user.member.errors.tap { |member_errors| member_errors.delete(:name) })
    errors.add(:slack_user_id, :taken) if user.member.persisted? && user.member.user_registered?
    user.valid?
    copy_password_errors
    errors.empty?
  end

  # エラー文の項目名を、この画面の表記に合わせる
  def copy_password_errors
    user.errors.select { |error| error.attribute.in?(%i[password password_confirmation]) }.each do |error|
      options = error.options.except(:message)
      options[:attribute] = self.class.human_attribute_name(:password) if options.key?(:attribute)
      errors.add(error.attribute, error.type, **options)
    end
  end
end
