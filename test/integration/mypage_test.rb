require "test_helper"

class MypageTest < ActionDispatch::IntegrationTest
  setup do
    @user = create(:user)
    log_in_as @user
  end

  test "マイページ以外では、ヘッダーからマイページへ移動できる" do
    get edit_password_path

    assert_select "header a[href=?]", mypage_path, "マイページ"
  end

  test "氏名、パスワード変更、ログアウトが表示される" do
    get mypage_path

    assert_select "main p", /#{@user.name}/
    assert_select "main a[href=?]", edit_password_path
    assert_select "main form[action=?]", logout_path
  end

  test "パスワードを変更すると、新しいパスワードでログインできる" do
    change_password
    assert_redirected_to mypage_path

    delete logout_path
    log_in_as @user, password: "new-password"
    assert_redirected_to dashboard_path
  end

  test "元のパスワードが違うと変更できない" do
    change_password(password_challenge: "wrong")

    assert_response :unprocessable_content
    assert_select ".errors li", "元のパスワードが正しくありません"
    assert @user.reload.authenticate("password123")
  end

  test "元のパスワードを送らなくても変更できない" do
    patch password_path, params: { user: { password: "new-password", password_confirmation: "new-password" } }

    assert_response :unprocessable_content
    assert @user.reload.authenticate("password123")
  end

  test "確認用と一致しない、または空のパスワードには変更できない" do
    change_password(password_confirmation: "different")
    assert_response :unprocessable_content

    change_password(password: "", password_confirmation: "")
    assert_response :unprocessable_content
    assert @user.reload.authenticate("password123")
  end

  private

  def change_password(**overrides)
    attributes = { password_challenge: "password123", password: "new-password", password_confirmation: "new-password" }
    patch password_path, params: { user: attributes.merge(overrides) }
  end
end
