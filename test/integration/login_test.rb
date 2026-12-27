require "test_helper"

class LoginTest < ActionDispatch::IntegrationTest
  test "正しい情報でログインすると、ダッシュボードが表示される" do
    log_in_as create(:user)

    assert_redirected_to dashboard_path
    follow_redirect!
    assert_select "h1", "ダッシュボード"
    assert_select "header a.logo[href=?]", dashboard_path
    assert_select "header button", "ログアウト"
  end

  test "IDとパスワードのどちらを間違えても、同じエラーを表示する" do
    user = create(:user)
    log_in_as user, password: "wrong-password"
    assert_response :unprocessable_content
    wrong_password_message = css_select(".flash--alert").text

    post login_path, params: { session: { slack_user_id: "UNOBODY", password: "password123" } }

    assert_equal "SlackユーザーIDまたはパスワードが正しくありません", wrong_password_message
    assert_equal wrong_password_message, css_select(".flash--alert").text
  end

  test "ログインを続けて試すと制限される" do
    user = create(:user)
    11.times { log_in_as user, password: "wrong-password" }

    assert_redirected_to login_path
  end

  test "ログアウトするとTOPページに移動し、ログインが必要な画面を開けない" do
    log_in_as create(:user)
    delete logout_path
    assert_redirected_to root_path

    get dashboard_path
    assert_redirected_to login_path
  end
end
