require "test_helper"

class SlackEventsTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper
  include SlackHelper

  NAMES = { "UASKER" => "質問 する人", "UHELPER" => "回答 する人", "UEXPERT" => "指名 された人" }.freeze
  URL = "https://docs.example.com/manual"

  test "URL確認に応答する" do
    post_slack({ type: "url_verification", challenge: "abc" })

    assert_response :success
    assert_equal "abc", response.parsed_body["challenge"]
  end

  test "署名が不正、古い、または設定されていないリクエストを拒否する" do
    payload = payload_for({ "ts" => "1.0", "user" => "UASKER", "text" => "a" })

    assert_no_enqueued_jobs do
      post_slack(payload, secret: "wrong")
      assert_response :unauthorized
      post_slack(payload, timestamp: 6.minutes.ago.to_i)
      assert_response :unauthorized
      post slack_events_path, params: payload.to_json, headers: { "Content-Type" => "application/json" }
      assert_response :unauthorized
      ENV["SLACK_SIGNING_SECRET"] = nil
      post_slack(payload)
      assert_response :unauthorized
    end
  end

  test "壊れたJSONでもエラーにならない" do
    post_slack("{")

    assert_response :bad_request
  end

  test "同じイベントを2回受信しても、処理は1回だけ" do
    payload = payload_for({ "ts" => "1.0", "user" => "UASKER", "text" => "a" }, event_id: "Ev1")

    assert_enqueued_jobs(1) { 2.times { post_slack(payload) } }
    assert_response :success
  end

  test "対象外のチャンネルの投稿は保存しない" do
    deliver("ts" => "1.0", "user" => "UASKER", "text" => "a", "channel" => "C9999")

    assert_response :success
    assert_equal 0, Question.count
  end

  test "投稿すると、本文が質問一覧に表示され、メンションした人が指名先になる" do
    ask("<@UEXPERT> <@UASKER> 教えてください")
    question = Question.last

    assert_equal [ "指名 された人" ], question.assignees.map(&:name)
    assert_equal Time.zone.at(1_700_000_000), question.asked_at.floor
    assert_equal "https://example.slack.com/archives/C0001/p1700000000000100", question.slack_permalink

    log_in_as create(:user)
    get questions_path
    assert_select "tbody td", "質問 する人"
    assert_select "tbody td", "@指名 された人 @質問 する人 教えてください"
  end

  test "返信を回答として保存し、質問者本人の返信は集計から外す" do
    ask
    reply("手順書です <#{URL}|極秘の表示名>")
    reply("ありがとうございます", user: "UASKER", ts: "1700000300.000100")
    question = Question.last

    assert_equal [ "回答 する人" ], question.answerers.map(&:name)
    assert_equal 2, question.answers.count
    assert_equal [ [ URL, URL ] ], Document.pluck(:url, :title)
  end

  test "同じリンクが再び貼られたら、記録済みの作成者を引き継ぐ" do
    author = create(:member)
    document = create(:document, url: URL, author: author)
    ask
    reply("<#{URL}>")

    assert_equal [ document ], Answer.last.documents.to_a
    assert_equal [ author ], Question.last.answers.flat_map(&:documents).map(&:author)
  end

  test "返信の本文は、ジョブの引数にもデータベースにも残さない" do
    ask
    post_slack payload_for({ "ts" => "2.0", "thread_ts" => "1700000000.000100", "user" => "UHELPER", "text" => "極秘の返信" })
    assert_equal 1, enqueued_jobs.size
    assert_no_match(/極秘/, enqueued_jobs.inspect)
    assert_empty Answer.column_names & %w[text body content message]
  end

  test "元の質問が保存されていない返信は無視する" do
    reply("回答です")

    assert_equal 0, Answer.count
  end

  test "編集で変わった本文・リンク・指名先を反映し、管理職の訂正は残す" do
    ask("<@UEXPERT>")
    reply("<#{URL}>")
    manual = create(:document, url: nil)
    Answer.last.documents << manual
    corrected = create(:member)
    Question.last.assignees << corrected

    change("1700000200.000100", from: "<#{URL}>", to: "<https://docs.example.com/new>")
    change("1700000000.000100", from: "<@UEXPERT>", to: "<@UHELPER> 直しました")

    assert_equal [ nil, "https://docs.example.com/new" ], Answer.last.documents.map(&:url).sort_by(&:to_s)
    assert_equal "@回答 する人 直しました", Question.last.content
    assert_equal [ corrected.name, "回答 する人" ].sort, Question.last.assignees.map(&:name).sort
  end

  test "返信を削除するとその回答だけを、投稿を削除すると質問ごと消し、資料は残す" do
    ask("<@UEXPERT>")
    reply("<#{URL}>")
    deliver("subtype" => "message_deleted", "deleted_ts" => "1700000200.000100")
    assert_equal [ 1, 0, 1 ], [ Question.count, Answer.count, Document.count ]

    reply("<#{URL}>", ts: "1700000400.000100")
    deliver("subtype" => "message_deleted", "deleted_ts" => "1700000000.000100")
    assert_equal [ 0, 0, 0, 1 ], [ Question.count, Answer.count, QuestionAssignee.count, Document.count ]
  end

  test "質問の本文は保存するが、ログには残さない" do
    log = StringIO.new
    original_loggers = [ Rails.logger, ActionController::Base.logger, ActiveJob::Base.logger, ActiveRecord::Base.logger ]
    logger = ActiveSupport::Logger.new(log, level: :debug)
    Rails.logger = ActionController::Base.logger = ActiveJob::Base.logger = ActiveRecord::Base.logger = logger

    post_slack payload_for({ "ts" => "1700000000.000100", "user" => "UASKER", "text" => "極秘の本文",
                             "blocks" => [ { "type" => "rich_text", "elements" => [ { "text" => "極秘の本文" } ] } ] })
    with_slack_client(FakeClient.new(NAMES)) { perform_enqueued_jobs }

    assert_equal "極秘の本文", Question.last.content
    assert_match(/Slack::EventsController/, log.string)
    assert_no_match(/極秘|\\u6975/, log.string)
  ensure
    Rails.logger, ActionController::Base.logger, ActiveJob::Base.logger, ActiveRecord::Base.logger = original_loggers
  end

  private

  def deliver(event)
    with_slack_client(FakeClient.new(NAMES)) { perform_enqueued_jobs { post_slack(payload_for(event)) } }
  end

  def ask(text = "教えてください")
    deliver("ts" => "1700000000.000100", "user" => "UASKER", "text" => text)
  end

  def reply(text, user: "UHELPER", ts: "1700000200.000100")
    deliver("ts" => ts, "thread_ts" => "1700000000.000100", "user" => user, "text" => text)
  end

  def change(ts, from:, to:)
    deliver("subtype" => "message_changed", "message" => { "ts" => ts, "user" => "UASKER", "text" => to }, "previous_message" => { "text" => from })
  end
end
