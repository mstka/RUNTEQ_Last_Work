require "test_helper"

class StaticPagesControllerTest < ActionDispatch::IntegrationTest
  test "未ログインでもTOPページが表示される" do
    get root_path

    assert_response :success
    assert_select "h1", ApplicationHelper::SERVICE_NAME
  end

  test "フッターから利用規約とプライバシーポリシーに移動できる" do
    get root_path

    assert_select "footer a[href=?]", terms_path
    assert_select "footer a[href=?]", privacy_path
  end

  test "未ログインでも利用規約が表示される" do
    get terms_path

    assert_response :success
    assert_select "h1", "利用規約"
  end

  test "プライバシーポリシーに、本文を保存するのは質問だけであることが書かれている" do
    get privacy_path

    assert_response :success
    assert_select "strong", "Slackの投稿のうち、本文を保存するのは質問だけです。"
  end
end
