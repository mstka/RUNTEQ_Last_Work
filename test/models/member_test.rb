require "test_helper"

class MemberTest < ActiveSupport::TestCase
  test "SlackユーザーIDと氏名があれば有効" do
    assert build(:member).valid?
  end

  test "SlackユーザーIDと氏名は必須" do
    member = Member.new

    assert member.invalid?
    assert member.errors.of_kind?(:slack_user_id, :blank)
    assert member.errors.of_kind?(:name, :blank)
  end

  test "同じSlackユーザーIDは、大文字・小文字や空白が違っても重複して登録できない" do
    create(:member, slack_user_id: "U0001")
    duplicate = build(:member, slack_user_id: " u0001 ")

    assert duplicate.invalid?
    assert duplicate.errors.of_kind?(:slack_user_id, :taken)
  end

  test "データベースでもSlackユーザーIDの重複を防ぐ" do
    create(:member, slack_user_id: "U0001")

    assert_raises(ActiveRecord::RecordNotUnique) { build(:member, slack_user_id: "U0001").save!(validate: false) }
  end

  test "SlackユーザーIDの形式でない値は登録できない" do
    assert build(:member, slack_user_id: "田中").invalid?
    assert build(:member, slack_user_id: "C0001").invalid?
  end
end
