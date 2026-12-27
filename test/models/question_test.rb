require "test_helper"

class QuestionTest < ActiveSupport::TestCase
  test "質問から質問者・話題・指名先・回答を取得できる" do
    question = create(:question, topic: create(:topic, name: "請求"))
    assignee = create(:question_assignee, question: question)
    answer = create(:answer, question: question)
    question.reload

    assert_kind_of Member, question.asker
    assert_equal "請求", question.topic.name
    assert_equal [ assignee.member ], question.assignees
    assert_equal [ answer ], question.answers
  end

  test "話題が未設定でも保存できるが、質問者は必須" do
    assert build(:question, topic: nil).valid?
    assert build(:question, asker: nil).invalid?
  end

  test "返信の本文を保存するカラムがない" do
    assert_empty Answer.column_names & %w[text body content message]
  end

  test "同じ投稿は重複して保存できない" do
    question = create(:question)

    assert build(:question, slack_message_ts: question.slack_message_ts).invalid?
  end

  test "質問を削除すると、指名先と回答も削除される" do
    question = create(:question)
    create(:question_assignee, question: question)
    create(:answer, question: question, documents: [ create(:document) ])

    assert_difference({ "QuestionAssignee.count" => -1, "Answer.count" => -1, "AnswerDocument.count" => -1, "Document.count" => 0 }) do
      question.reload.destroy!
    end
  end

  test "同じ質問に同じ指名先を重複して登録できない" do
    assignee = create(:question_assignee)
    duplicate = build(:question_assignee, question: assignee.question, member: assignee.member)

    assert duplicate.invalid?
    assert_raises(ActiveRecord::RecordNotUnique) { duplicate.save!(validate: false) }
  end

  test "話題の名前は重複できない" do
    create(:topic, name: "請求")

    assert build(:topic, name: " 請求 ").invalid?
  end
end
