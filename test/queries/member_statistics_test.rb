require "test_helper"

class MemberStatisticsTest < ActiveSupport::TestCase
  setup do
    @member = create(:member)
    @document = create(:document, author: @member)
  end

  test "質問数・回答数・負荷割合を数え、外した回答は含めない" do
    create_list(:question, 2, asker: @member)
    create(:answer, member: @member)
    create(:answer, :excluded, member: @member)
    create_list(:answer, 3)
    create(:answer, :excluded)

    assert_equal 2, statistics.questions_count
    assert_equal 1, statistics.answers_count
    assert_in_delta 0.25, statistics.load_ratio
  end

  test "回答が0件でも割合は0になる" do
    assert_equal 0, statistics.load_ratio
    assert_equal 0, statistics.supported_answers_count
  end

  test "本人以外が答えた回答だけを、支えた回答として数える" do
    supported = create(:answer, documents: [ @document ])
    create(:answer, member: @member, documents: [ @document ])
    create(:answer, documents: [ create(:document) ])

    assert_equal [ supported ], statistics.supported_answers
    assert_equal [ [ supported.member, 1 ] ], statistics.helped_members
  end

  test "外した回答は、支えた回答として数えない" do
    create(:answer, :excluded, documents: [ @document ])

    assert_equal 0, statistics.supported_answers_count
    assert_equal 0, statistics.documents.first.answers_count
  end

  test "同じ回答で本人の資料が複数使われても1件と数え、資料ごとにはそれぞれ数える" do
    create(:answer, documents: [ @document, create(:document, author: @member) ])

    assert_equal 1, statistics.supported_answers_count
    assert_equal [ 1, 1 ], statistics.documents.map(&:answers_count)
  end

  test "資料の引用回数は、使われた資料の延べ数で、外した回答は含めない" do
    create(:answer, documents: [ @document, create(:document, author: @member) ])
    create(:answer, member: @member, documents: [ @document ])
    create(:answer, :excluded, documents: [ @document ])

    assert_equal 3, statistics.citations_count
  end

  test "サンプルデータを手計算した値と一致する" do
    SampleTeam.load!
    takahashi = MemberStatistics.new(Member.find_by!(name: "高橋 健"))

    # 外していない回答は全部で25件。高橋の回答は環境構築の1件だけ
    assert_equal 25, Answer.counted.count
    assert_equal 1, takahashi.answers_count
    assert_in_delta 1 / 25.0, takahashi.load_ratio
    # 請求書の手順書3件、環境構築のマニュアル4件（本人の回答を除く。よくある質問と併用の1件を含む）、よくある質問だけの1件
    assert_equal 8, takahashi.supported_answers_count
    # 請求書の手順書3回、環境構築のマニュアル5回（本人の回答を含む）、よくある質問2回
    assert_equal 10, takahashi.citations_count
  end

  private

  def statistics
    @statistics ||= MemberStatistics.new(@member)
  end
end
