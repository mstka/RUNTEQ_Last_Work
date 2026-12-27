require "test_helper"

class Slack::EventParserTest < ActiveSupport::TestCase
  include SlackHelper

  test "投稿は、本文を含めて質問として扱う" do
    operation = parse("ts" => "1.0", "user" => "U1", "text" => "相談です <@U2>")

    assert_equal({ "type" => "question", "channel_id" => "C0001", "ts" => "1.0", "user_id" => "U1", "text" => "相談です <@U2>" }, operation)
  end

  test "返信からリンクを取り出す" do
    { "リンクなし" => [],
      "<https://example.com/a>" => [ "https://example.com/a" ],
      "<https://example.com/a|極秘の表示名>" => [ "https://example.com/a" ],
      "<https://example.com/a?x=1&amp;y=2> と <http://example.com/b|b> と <https://example.com/a?x=1&amp;y=2>" => [ "https://example.com/a?x=1&y=2", "http://example.com/b" ],
      "<mailto:a@example.com|a> <#C1|general> <!here> <@U2>" => [] }.each do |text, urls|
      operation = parse("ts" => "2.0", "thread_ts" => "1.0", "user" => "U1", "text" => text)

      assert_equal [ "answer", urls ], operation.values_at("type", "urls"), text
      assert_no_match(/極秘/, operation.to_json)
    end
  end

  test "対象外の組織・チャンネル・DM・Bot・参加通知は無視する" do
    message = { "ts" => "1.0", "user" => "U1", "text" => "a" }

    assert_not_nil parse(message)
    assert_nil Slack::EventParser.new(payload_for(message, team_id: "T9999")).operation
    [ { "channel" => "C9999" }, { "channel_type" => "im" }, { "channel_type" => "group" }, { "bot_id" => "B1" },
      { "subtype" => "bot_message" }, { "subtype" => "channel_join" }, { "type" => "reaction_added" } ].each do |difference|
      assert_nil parse(message.merge(difference)), difference.inspect
    end
  end

  test "対象の組織とチャンネルが設定されていなければ、何も受け付けない" do
    ENV["SLACK_CHANNEL_ID"] = nil

    assert_nil parse("ts" => "1.0", "user" => "U1", "text" => "a", "channel" => nil)
  end

  test "編集は、変わったメンションとリンクだけを取り出す" do
    operation = parse_change("<@U2> <https://example.com/a>", "<@U3> <https://example.com/a> <https://example.com/b>")

    assert_equal [ %w[U3], %w[U2], [ "https://example.com/b" ], [] ],
                 operation.values_at("added_mentions", "removed_mentions", "added_urls", "removed_urls")
  end

  test "質問の本文が変わったら、新しい本文を渡す" do
    assert_equal "<@U2> 後", parse_change("<@U2> 前", "<@U2> 後")["text"]
  end

  test "返信の本文は渡さず、メンションもリンクも変わらなければ無視する" do
    assert_nil parse_change("極秘の前", "極秘の後", "thread_ts" => "0.5")
    assert_no_match(/極秘/, parse_change("極秘の前", "極秘の後 <https://example.com/a>", "thread_ts" => "0.5").to_json)
  end

  test "本文が変わらない通知（リンクのプレビュー表示など）は無視する" do
    assert_nil parse_change("<@U2> 同じ", "<@U2> 同じ")
  end

  test "返信がある投稿の削除（tombstone）も、削除として扱う" do
    operation = parse("subtype" => "message_changed", "message" => { "subtype" => "tombstone", "ts" => "1.0", "user" => "USLACKBOT" })

    assert_equal({ "type" => "delete", "channel_id" => "C0001", "ts" => "1.0" }, operation)
  end

  private

  def parse(event)
    Slack::EventParser.new(payload_for(event)).operation
  end

  def parse_change(before, after, message = {})
    parse("subtype" => "message_changed", "message" => { "ts" => "1.0", "user" => "U1", "text" => after }.merge(message), "previous_message" => { "text" => before })
  end
end
