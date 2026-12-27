require "test_helper"

class Slack::MessageTextTest < ActiveSupport::TestCase
  test "Slackの記法を、読みやすい文章に直す" do
    { "<@U1> さん、<@U2|suzuki> さん" => "@田中 聡 さん、@U2 さん",
      "<https://example.com/a?x=1&amp;y=2> と <https://example.com/b|手順書>" => "https://example.com/a?x=1&y=2 と 手順書",
      "<!here> <#C1|general> で <mailto:a@example.com|a@example.com> へ" => "@here #general で a@example.com へ",
      "1行目\n2行目 &lt;b&gt; &amp;" => "1行目\n2行目 <b> &",
      " " => nil }.each do |text, plain|
      if plain.nil?
        assert_nil Slack::MessageText.new(text).to_plain
      else
        assert_equal plain, Slack::MessageText.new(text).to_plain("U1" => "田中 聡")
      end
    end
  end
end
