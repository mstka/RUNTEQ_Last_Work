# 画面の確認に使う、架空のチームのデータ。人物名・話題・資料はすべて架空。
# 何度実行しても同じデータになり、日時だけが実行日を基準に更新される。
class SampleTeam
  CHANNEL_ID = "CSAMPLE"

  MEMBERS = {
    sato: "佐藤 一郎", suzuki: "鈴木 花子", takahashi: "高橋 健", tanaka: "田中 聡", ito: "伊藤 美咲",
    watanabe: "渡辺 翔", yamamoto: "山本 葵", nakamura: "中村 蓮", kobayashi: "小林 結衣", kato: "加藤 大輝"
  }.freeze

  TOPICS = { invoice: "請求書の発行", leave: "勤怠・休暇", setup: "開発環境の準備", support: "顧客対応", tools: "社内ツールの使い方" }.freeze

  # 名前 => [ 資料名, 作成者, リンク ]
  DOCUMENTS = {
    invoice_manual: [ "請求書発行の手順書", :takahashi, "https://docs.example.com/invoice" ],
    leave_guide: [ "休暇申請ガイド", :ito, "https://docs.example.com/leave" ],
    setup_guide: [ "環境構築マニュアル", :takahashi, "https://docs.example.com/setup" ],
    setup_faq: [ "環境構築のよくある質問", :takahashi, "https://docs.example.com/setup-faq" ],
    support_templates: [ "問い合わせ返信の文例集", :kobayashi, "https://docs.example.com/support-templates" ],
    tool_list: [ "社内ツール一覧", nil, "https://docs.example.com/tools" ],
    refund_talk: [ "返金対応の口頭説明", :suzuki, nil ]
  }.freeze

  # [ 何日前, 質問者, 話題, 本文, 指名先, 返信 [ 回答者, 使った資料, :excluded ], 確認済みか ]
  QUESTIONS = [
    # 佐藤に回答が集中している話題
    [ 1, :kato, :invoice, "今月分の請求書って、発行の締め切りはいつですか？",
      %i[sato], [ [ :sato ] ], false ],
    [ 3, :nakamura, :invoice, "請求書の宛名を間違えて発行してしまいました。差し替えはどうすればいいでしょうか？",
      %i[sato], [ [ :sato, %i[invoice_manual] ], [ :nakamura, [], :excluded ] ], true ],
    [ 6, :yamamoto, :invoice, "請求書の発行を初めて担当します。最初に何から始めればいいですか？",
      %i[sato], [ [ :sato ] ], true ],
    [ 9, :watanabe, :invoice, "取引先から請求書の再発行を頼まれました。前と同じ番号で出して大丈夫ですか？",
      %i[sato suzuki], [ [ :sato ] ], true ],
    [ 14, :kato, :invoice, "請求書に載せる振込先の情報は、どこで確認できますか？",
      [], [ [ :sato, %i[invoice_manual] ] ], true ],
    [ 20, :kobayashi, :invoice, "請求書の金額が見積書と合いません。どちらに合わせて直せばいいですか？",
      %i[sato], [ [ :suzuki, %i[invoice_manual] ] ], true ],
    # 回答者が分散している話題
    [ 2, :nakamura, :leave, "有給の申請は、何日前までに出せばいいですか？",
      %i[ito], [ [ :ito ] ], true ],
    [ 5, :kato, :leave, "午前だけ休みたいのですが、勤怠はどう入力すればいいですか？",
      %i[ito], [ [ :suzuki, %i[leave_guide] ], [ :kato, [], :excluded ] ], true ],
    [ 11, :watanabe, :leave, "打刻を忘れた日があります。あとから直せますか？",
      [], [ [ :tanaka, %i[leave_guide] ] ], true ],
    [ 17, :yamamoto, :leave, "来月、連続で5日休みたいです。申請のしかたを教えてください。",
      %i[ito], [ [ :kobayashi, %i[leave_guide] ], [ :ito ] ], true ],
    # 高橋の資料が、他の人の回答を支えている話題
    [ 1, :kato, :setup, "開発環境の構築で、データベースにつながりません。何を確認すればいいですか？",
      %i[takahashi], [ [ :watanabe, %i[setup_guide] ] ], false ],
    [ 4, :nakamura, :setup, "コンテナを起動すると、ポートが使用中だと表示されます。どう直せばいいですか？",
      %i[takahashi], [ [ :yamamoto, %i[setup_guide setup_faq] ] ], true ],
    [ 8, :kobayashi, :setup, "テストが手元でだけ失敗します。環境の設定で足りないものはありますか？",
      %i[watanabe], [ [ :watanabe, %i[setup_guide] ], [ :kobayashi, [], :excluded ] ], true ],
    [ 13, :kato, :setup, "新しいパソコンに開発環境を作り直したいです。手順はありますか？",
      [], [ [ :takahashi, %i[setup_guide] ] ], true ],
    [ 22, :ito, :setup, "ライブラリのインストールの途中で止まってしまいます。同じことになった方はいますか？",
      %i[takahashi], [ [ :nakamura, %i[setup_faq] ] ], true ],
    [ 7, :yamamoto, :support, "返品したいという問い合わせが来ました。どう返信すればいいですか？",
      %i[suzuki], [ [ :suzuki ], [ :kobayashi, %i[support_templates] ] ], true ],
    [ 12, :watanabe, :support, "お客様から返金の希望がありました。どこまで私の判断で対応していいですか？",
      %i[suzuki], [ [ :tanaka, %i[support_templates refund_talk] ] ], true ],
    [ 19, :nakamura, :support, "問い合わせの返信が遅れてしまったとき、最初に何と書けばいいですか？",
      [], [ [ :suzuki, %i[support_templates] ] ], true ],
    [ 10, :ito, :tools, "経費の精算に使うツールはどれですか？",
      [], [ [ :nakamura, %i[tool_list] ] ], false ],
    [ 0, :watanabe, :tools, "会議室の予約ツールにログインできません。どなたに聞けばいいですか？",
      %i[tanaka], [], false ],
    [ 2, :kobayashi, nil, "名刺を追加で作りたいのですが、どこから申し込めばいいですか？",
      %i[tanaka], [ [ :tanaka, %i[tool_list] ] ], false ],
    # 以前の質問
    [ 35, :yamamoto, :invoice, "先月の請求書の控えは、どこに保存されていますか？",
      %i[sato], [ [ :suzuki ] ], true ],
    [ 40, :kato, :setup, "開発用のアカウントを作ってほしいです。どこに申請すればいいですか？",
      %i[takahashi], [ [ :watanabe, %i[setup_guide] ] ], true ],
    [ 47, :nakamura, :leave, "慶弔休暇の日数は、どこを見れば分かりますか？",
      %i[ito], [ [ :ito, %i[leave_guide] ] ], true ]
  ].freeze

  def self.load!(...)
    new(...).load!
  end

  # 架空のデータだけを削除する。
  # 利用者が登録に使ったメンバーや、実際の質問・資料で使われているメンバーは残す
  def self.delete!
    ApplicationRecord.transaction do
      Question.where(slack_channel_id: CHANNEL_ID).destroy_all
      urls = DOCUMENTS.values.filter_map(&:last)
      titles_without_url = DOCUMENTS.values.select { |_, _, url| url.nil? }.map(&:first)
      Document.where(url: urls).or(Document.where(url: nil, title: titles_without_url))
              .where.missing(:answer_documents).destroy_all
      Member.where(slack_user_id: member_ids).where.missing(:user, :documents).each(&:destroy)
      Topic.where(name: TOPICS.values).where.missing(:questions).destroy_all
    end
  end

  def self.member_ids
    Array.new(MEMBERS.size) { |index| format("USAMPLE%02d", index + 1) }
  end

  def initialize(now: Time.current)
    @now = now
  end

  def load!
    ApplicationRecord.transaction do
      load_members
      load_topics
      load_documents
      QUESTIONS.each.with_index(1) { |row, number| load_question(row, number) }
    end
  end

  private

  attr_reader :now

  def load_members
    @members = MEMBERS.zip(self.class.member_ids).to_h do |(key, name), slack_user_id|
      member = Member.find_or_initialize_by(slack_user_id: slack_user_id)
      member.update!(name: name)
      [ key, member ]
    end
  end

  def load_topics
    @topics = TOPICS.transform_values { |name| Topic.find_or_create_by!(name: name) }
  end

  def load_documents
    @documents = DOCUMENTS.transform_values do |title, author, url|
      document = url ? Document.find_or_initialize_by(url: url) : Document.find_or_initialize_by(title: title, url: nil)
      document.update!(title: title, author: @members[author])
      document
    end
  end

  def load_question((days_ago, asker, topic, content, assignees, replies, confirmed), number)
    asked_at = now - days_ago.days - 1.hour
    question = Question.find_or_initialize_by(slack_message_ts: format("SAMPLE-Q%02d", number))
    question.update!(
      asker: @members.fetch(asker), topic: @topics[topic], slack_channel_id: CHANNEL_ID,
      asked_at: asked_at, confirmed_at: (asked_at + 1.day if confirmed),
      assignees: @members.values_at(*assignees),
      content: [ *MEMBERS.values_at(*assignees).map { |name| "@#{name}" }, content ].join(" ")
    )
    replies.each.with_index(1) { |reply, index| load_answer(question, reply, index) }
  end

  def load_answer(question, (member, documents, excluded), index)
    answer = Answer.find_or_initialize_by(slack_message_ts: "#{question.slack_message_ts}-A#{index}")
    answer.update!(
      question: question, member: @members.fetch(member), is_excluded: excluded == :excluded,
      answered_at: question.asked_at + (index * 10).minutes, documents: @documents.values_at(*documents)
    )
  end
end
