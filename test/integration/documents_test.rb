require "test_helper"

class DocumentsTest < ActionDispatch::IntegrationTest
  setup do
    log_in_as create(:user)
    @author = create(:member, name: "高橋 健")
    @document = create(:document, :author_unrecorded, title: "手順書")
    @answer = create(:answer, documents: [ @document ])
    @question = @answer.question
  end

  test "資料一覧を表示し、作成者が未記録の資料を絞り込める" do
    create(:document, author: @author)
    get documents_path
    assert_select "tbody tr", 2
    assert_select ".filter strong", "1件"

    get documents_path(author: "unrecorded")
    assert_select "tbody tr", 1
    assert_select "tbody td", "手順書"
  end

  test "http・https以外のURLはリンクにしない" do
    @document.update_column(:url, "javascript:alert(1)")

    [ documents_path, question_path(@question) ].each do |path|
      get path
      assert_select "a[href^=?]", "javascript", 0
    end
  end

  test "質問詳細に、どの回答でどの資料が使われたかを表示する" do
    get question_path(@question)

    assert_select "#answer_#{@answer.id} .support a[href=?]", @document.url, "手順書"
    assert_select "#answer_#{@answer.id} .support span", "作成者：未記録"
  end

  test "作成者を選ぶと保存され、同じ資料を使った別の質問にも表示される" do
    other = create(:answer, documents: [ @document ])
    patch question_document_path(@question, @document), params: { document: { author_id: @author.id } }
    assert_redirected_to question_path(@question)

    get question_path(other.question)
    assert_select ".support li", /作成者：\s*高橋 健/
  end

  test "作成者を選ぶだけで送信される" do
    get question_path(@question)

    assert_select ".support form[data-controller=autosubmit][data-action='change->autosubmit#submit'] select"
  end

  test "リンクのない資料を回答に紐づけて保存する" do
    add_document(title: "口頭での説明", author_id: @author.id)

    assert_redirected_to question_path(@question)
    document = @answer.reload.documents.find_by!(title: "口頭での説明")
    assert_equal [ @author, nil ], [ document.author, document.url ]
  end

  test "登録済みのリンクを手動で追加すると、既存の資料と作成者を使う" do
    existing = create(:document, author: @author)

    assert_no_difference("Document.count") { add_document(title: "別の名前", url: existing.url) }
    assert_includes @answer.reload.documents, existing
    assert_equal @author, existing.reload.author
  end

  test "資料名が空、リンクが不正、別の質問の回答のときは、エラーを表示する" do
    { { title: "" } => "資料名を入力してください",
      { title: "資料", url: "javascript:alert(1)" } => "資料リンクはhttpまたはhttpsで始まるURLを入力してください",
      { title: "資料", answer_id: create(:answer).id } => "回答を選んでください" }.each do |attributes, message|
      assert_no_difference("Document.count") { add_document(**attributes) }
      assert_response :unprocessable_content
      assert_select ".errors li", message
    end
  end

  test "資料を編集すると、資料一覧に反映される" do
    patch document_path(@document), params: { document: { title: "新しい手順書", author_id: @author.id, url: "https://docs.example.com/new" } }
    assert_redirected_to documents_path

    follow_redirect!
    assert_select "tbody td", "新しい手順書"
    assert_select "tbody td", "高橋 健"
  end

  test "編集の入力エラーは同じ画面に表示する" do
    patch document_path(@document), params: { document: { title: "", author_id: "", url: "" } }

    assert_response :unprocessable_content
    assert_select ".errors li", "資料名を入力してください"
  end

  test "資料を削除しても、質問と回答は残る" do
    assert_difference({ "Document.count" => -1, "AnswerDocument.count" => -1, "Answer.count" => 0, "Question.count" => 0 }) do
      delete document_path(@document)
    end
    assert_redirected_to documents_path
  end

  private

  def add_document(**attributes)
    post question_documents_path(@question), params: { manual_document: { answer_id: @answer.id, **attributes } }
  end
end
