require "test_helper"

class UserFlowTest < ActionDispatch::IntegrationTest
  test "登録するとすぐに利用でき、ログインし直しても利用できる" do
    post signup_path, params: { user_registration: { name: "田中 聡", slack_user_id: "U0001", password: "password123", password_confirmation: "password123" } }
    protected_paths = [ dashboard_path, questions_path, documents_path, members_path ]
    protected_paths.each do |path|
      get path
      assert_response :success, path
    end
    delete logout_path

    post login_path, params: { session: { slack_user_id: "u0001", password: "password123" } }
    protected_paths.each do |path|
      get path
      assert_response :success, path
    end
  end

  test "未ログインでは、閲覧も変更もできない" do
    question = create(:question)
    document = create(:document)

    [ questions_path, question_path(question), documents_path, edit_document_path(document), members_path, member_path(question.asker) ].each do |path|
      get path
      assert_redirected_to login_path, path
    end
    patch question_path(question), params: { question: { assignee_ids: [ create(:member).id ] } }
    delete document_path(document)

    assert_empty question.reload.assignees
    assert Document.exists?(document.id)
  end

  test "質問の訂正が、人ごとの集計と質問一覧に反映される" do
    log_in_as create(:user)
    question = create(:question, content: "経費精算の方法は？")
    wrong, right = create_pair(:member)
    answer = create(:answer, question: question, member: wrong)
    thanks = create(:answer, question: question, member: right)

    patch exclude_question_answer_path(question, thanks)
    patch question_path(question), params: { question: { answerer_ids: { answer.id => right.id } } }

    assert_equal [ "0回", "0%" ], stats_of(wrong).values_at("回答した回数", "社内での負荷割合")
    assert_equal [ "1回", "100%" ], stats_of(right).values_at("回答した回数", "社内での負荷割合")
    get questions_path
    assert_select "tbody td", /経費精算/
    assert_select "tbody td", right.name
  end

  test "資料の作成者を記録すると支えた回答数に反映され、資料を削除すると消える" do
    log_in_as create(:user)
    author = create(:member)
    document = create(:document, :author_unrecorded)
    answer = create(:answer, documents: [ document ])
    assert_equal "0件", stats_of(author)["支えた回答数"]

    patch question_document_path(answer.question, document), params: { document: { author_id: author.id } }
    assert_equal "1件", stats_of(author)["支えた回答数"]
    assert_select ".people li", /#{answer.member.name}/

    delete document_path(document)
    assert_equal "0件", stats_of(author)["支えた回答数"]
  end

  private

  def stats_of(member)
    get member_path(member)
    css_select(".stat").to_h { |stat| [ stat.at("dt").text, stat.at("dd").text ] }
  end
end
