require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "メンバーとパスワードがあれば有効" do
    assert build(:user).valid?
  end

  test "パスワードは必須" do
    user = build(:user, password: nil)

    assert user.invalid?
    assert user.errors.of_kind?(:password, :blank)
  end

  test "パスワードは8文字以上" do
    assert build(:user, password: "a" * 7).invalid?
    assert build(:user, password: "a" * 8).valid?
  end

  test "確認用のパスワードと一致しなければ無効" do
    user = build(:user, password_confirmation: "different")

    assert user.invalid?
    assert user.errors.of_kind?(:password_confirmation, :confirmation)
  end

  test "同じメンバーは二重に登録できない" do
    user = build(:user, member: create(:user).member)

    assert user.invalid?
    assert user.errors.of_kind?(:member_id, :taken)
  end
end
