require "test_helper"

class StatisticsTest < ActionDispatch::IntegrationTest
  setup do
    SampleTeam.load!
    log_in_as create(:user)
  end

  test "ダッシュボードからメンバー一覧、人ごとの集計へ移動できる" do
    get dashboard_path
    assert_select "a[href=?]", members_path
    get members_path
    member = Member.find_by!(name: "高橋 健")
    assert_select "a[href=?]", member_path(member), "高橋 健"

    get member_path(member)
    assert_select ".stat--main dd", "8件"
  end
end
