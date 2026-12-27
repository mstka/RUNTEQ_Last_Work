require "test_helper"

class SampleTeamTaskTest < ActiveSupport::TestCase
  include RakeHelper

  test "架空のデータを入れ、SAMPLE_DATA=offで削除する" do
    capture_io { run_task("sample_team:sync") }
    assert_equal 24, Question.count

    capture_io { run_task("sample_team:sync", env: { "SAMPLE_DATA" => "off" }) }
    assert_equal [ 0, 0, 0, 0 ], [ Question, Member, Document, Topic ].map(&:count)
  end
end
