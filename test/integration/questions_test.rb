require "test_helper"

class QuestionsTest < ActionDispatch::IntegrationTest
  setup do
    log_in_as create(:user)
    @question = create(:question)
    @member = create(:member, name: "鈴木 花子")
  end

  test "質問一覧を新しい順に表示する" do
    older = create(:question, asked_at: 2.days.ago)
    get questions_path

    assert_equal [ @question.id, older.id ].map(&:to_s), css_select("tbody tr td:first-child").map { |cell| cell.text.strip }
  end

  test "質問一覧にページネーションがある" do
    create_list(:question, 25)
    get questions_path

    assert_select "tbody tr", 25
    assert_select ".pagination a", "次へ"
  end

  test "質問詳細に、指名先と回答者を分けて表示する" do
    create(:question_assignee, question: @question, member: @member)
    answer = create(:answer, question: @question)
    get question_path(@question)

    assert_select "h1", "質問情報編集"
    assert_select "#assignees input[checked]", 1
    assert_select "#assignees input[checked][value=?]", @member.id.to_s
    assert_select ".answer__name", answer.member.name
    assert_select "a", "一覧に戻る"
  end

  test "Slackの投稿へのリンクを表示する" do
    @question.update!(slack_permalink: "https://example.slack.com/archives/C0001/p1")
    get question_path(@question)

    assert_select "a[href=?]", @question.slack_permalink
  end

  test "指名先を追加し、質問一覧へ移動する" do
    save_question(assignee_ids: [ "", @member.id ])

    assert_redirected_to questions_path
    assert_equal [ @member ], @question.reload.assignees.to_a
  end

  test "同じ指名先を重複して送っても、1人だけ保存する" do
    create(:question_assignee, question: @question, member: @member)
    save_question(assignee_ids: [ @member.id, @member.id ])

    assert_equal [ @member ], @question.reload.assignees.to_a
  end

  test "指名先を外す" do
    create(:question_assignee, question: @question, member: @member)
    save_question(assignee_ids: [ "" ])

    assert_redirected_to questions_path
    assert_empty @question.reload.assignees
  end

  test "回答者を選び直す" do
    answer = create(:answer, question: @question)
    save_question(answerer_ids: { answer.id => @member.id })

    assert_redirected_to questions_path
    get question_path(@question)
    assert_select ".answer__name", "鈴木 花子"
  end

  test "別の質問の回答は変更できない" do
    answer = create(:answer)
    save_question(answerer_ids: { answer.id => @member.id })

    assert_not_equal @member, answer.reload.member
  end

  test "回答から外し、元に戻せる" do
    answer = create(:answer, question: @question)

    patch exclude_question_answer_path(@question, answer)
    assert_empty Answer.counted
    follow_redirect!
    assert_select ".answer--excluded .badge", "回答から外しています"

    patch restore_question_answer_path(@question, answer)
    assert_equal [ answer ], Answer.counted.to_a
  end

  test "本文をそのまま表示し、HTMLとしては解釈しない" do
    @question.update!(content: "1行目\n<b>2行目</b>")
    get question_path(@question)

    assert_equal "1行目\n<b>2行目</b>", css_select(".content").text
  end

  test "一覧では、長い本文を途中まで表示する" do
    @question.update!(content: "あ" * 100)
    create(:question, content: nil)
    get questions_path

    assert_select "tbody td", "#{"あ" * 37}..."
    assert_select "tbody td", "本文はありません"
  end

  private

  def save_question(**attributes)
    patch question_path(@question), params: { question: attributes }
  end
end
