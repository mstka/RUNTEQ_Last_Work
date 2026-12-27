require "test_helper"

# データが増えても、画面を開くときの問い合わせ回数が増えないことを確認する
class QueryCountTest < ActionDispatch::IntegrationTest
  setup do
    log_in_as create(:user)
    @author = create(:member)
    @topic = create(:topic)
  end

  test "一覧と集計の問い合わせ回数は、データの件数によらず一定" do
    add_questions(26) # 2ページ以上になる件数から始める
    paths = [ questions_path, documents_path, members_path, member_path(@author), question_path(Question.first) ]
    before = paths.index_with { |path| count_queries { get path } }
    add_questions(10)
    after = paths.index_with { |path| count_queries { get path } }

    puts before if ENV["SHOW_QUERY_COUNTS"]
    assert_equal before, after
  end

  private

  def add_questions(count)
    count.times do
      question = create(:question, topic: @topic)
      create(:question_assignee, question: question)
      2.times { create(:answer, question: question, documents: create_list(:document, 2, author: @author)) }
    end
  end

  def count_queries(&)
    # テストではクエリキャッシュが画面をまたいで残るため、キャッシュから返った分も数える
    count = 0
    counter = ->(*, payload) { count += 1 unless payload[:name].in?(%w[SCHEMA TRANSACTION]) }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &)
    assert_response :success
    count
  end
end
