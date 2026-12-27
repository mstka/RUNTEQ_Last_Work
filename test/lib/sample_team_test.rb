require "test_helper"

class SampleTeamTest < ActiveSupport::TestCase
  test "何度実行してもデータが重複しない" do
    SampleTeam.load!
    models = [ Member, Topic, Question, QuestionAssignee, Answer, Document, AnswerDocument ]

    assert_equal 10, Member.count
    assert_no_difference(models.map { |model| -> { model.count } }) { SampleTeam.load! }
  end

  test "削除しても、実際の質問と、そこで使われているメンバー・資料は残る" do
    SampleTeam.load!
    member = Member.find_by!(slack_user_id: "USAMPLE01")
    document = Document.find_by!(url: "https://docs.example.com/invoice")
    answer = create(:answer, member: member, documents: [ document ])
    user = create(:user, member: Member.find_by!(slack_user_id: "USAMPLE02"))

    SampleTeam.delete!

    assert_equal [ answer.question ], Question.all.to_a
    assert_equal [ member ], [ answer.reload.member ]
    assert_equal [ document ], Document.all.to_a
    assert User.exists?(user.id)
  end
end
