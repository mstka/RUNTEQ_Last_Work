require "test_helper"

class TrialDataTaskTest < ActiveSupport::TestCase
  include RakeHelper

  setup do
    create(:user)
    create(:answer, documents: [ create(:document) ], question: create(:question, topic: create(:topic)))
    create(:question_assignee)
  end

  test "確認すると試行データをすべて削除する" do
    answer_with("削除する")

    assert_equal [ 0 ], TrialData.counts.values.uniq
  end

  test "確認の入力が違えば何も削除しない" do
    assert_no_difference("Member.count") do
      assert_raises(SystemExit) { answer_with("yes") }
    end
  end

  private

  def answer_with(input)
    original = $stdin
    $stdin = StringIO.new("#{input}\n")
    capture_io { run_task("trial_data:delete") }
  ensure
    $stdin = original
  end
end
