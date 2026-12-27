require "test_helper"

class SignupTest < ActionDispatch::IntegrationTest
  test "登録すると利用者とメンバーが紐づき、すぐにダッシュボードを使える" do
    assert_difference [ "User.count", "Member.count" ], 1 do
      sign_up
    end

    user = User.last
    assert_equal [ "U0001", "田中 聡" ], [ user.slack_user_id, user.name ]
    assert_redirected_to dashboard_path
    follow_redirect!
    assert_response :success
    assert_select "h1", "ダッシュボード"
  end

  test "Slackから取り込み済みのメンバーがいれば紐づけ、氏名は書き換えない" do
    member = create(:member, slack_user_id: "U0001", name: "取り込み済みの氏名")

    assert_no_difference("Member.count") { sign_up }

    assert_equal member, User.last.member
    assert_equal "取り込み済みの氏名", member.reload.name
  end

  test "同じSlackユーザーIDでは二重に登録できない" do
    create(:user, member: create(:member, slack_user_id: "U0001"))

    assert_no_difference("User.count") { sign_up }

    assert_response :unprocessable_content
    assert_select ".errors li", "SlackユーザーIDはすでに存在します"
  end

  test "入力エラーのときは何も保存せず、同じ画面にエラーを表示する" do
    assert_no_difference [ "User.count", "Member.count" ] do
      sign_up(name: "", slack_user_id: "", password: "short", password_confirmation: "")
    end

    assert_response :unprocessable_content
    assert_select ".errors li", "氏名を入力してください"
    assert_select ".errors li", "SlackユーザーIDを入力してください"
    assert_select ".errors li", "パスワードは8文字以上で入力してください"
    assert_select ".errors li", "パスワード（確認用）とパスワードの入力が一致しません"
  end

  private

  def sign_up(**overrides)
    attributes = { name: "田中 聡", slack_user_id: "U0001", password: "password123", password_confirmation: "password123" }
    post signup_path, params: { user_registration: attributes.merge(overrides) }
  end
end
