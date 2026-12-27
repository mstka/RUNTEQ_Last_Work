require "test_helper"

class Slack::MemberResolverTest < ActiveSupport::TestCase
  include SlackHelper

  test "未登録のメンバーを氏名つきで保存し、2回目は同じメンバーを返す" do
    resolver = resolver_with("U0001" => "田中 聡")
    member = resolver.call("U0001")

    assert_equal "田中 聡", member.name
    assert_no_difference("Member.count") { assert_equal member, resolver.call("U0001") }
  end

  test "氏名を取得できなければIDで保存し、次に取得できたときに直す" do
    assert_equal "U0001", resolver_with.call("U0001").name
    assert_equal "田中 聡", resolver_with("U0001" => "田中 聡").call("U0001").reload.name
  end

  test "登録済みの氏名は上書きしない" do
    create(:member, slack_user_id: "U0001", name: "登録済み")

    assert_equal "登録済み", resolver_with("U0001" => "別の氏名").call("U0001").name
  end

  test "Botはメンバーにしない" do
    resolver = Slack::MemberResolver.new(client: FakeClient.new(bots: [ "U0001" ]))

    assert_no_difference("Member.count") { assert_nil resolver.call("U0001") }
  end

  private

  def resolver_with(names = {})
    Slack::MemberResolver.new(client: FakeClient.new(names))
  end
end
