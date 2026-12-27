require "test_helper"

class SampleTeamTest < ActiveSupport::TestCase
  test "何度実行してもデータが重複しない" do
    SampleTeam.load!
    models = [ Member, Topic, Question, QuestionAssignee, Answer, Document, AnswerDocument ]

    assert_equal 10, Member.count
    assert_no_difference(models.map { |model| -> { model.count } }) { SampleTeam.load! }
  end
end
