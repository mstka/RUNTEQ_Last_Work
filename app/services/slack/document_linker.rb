# 回答と資料リンクを紐づける。同じURLは既存の資料を使い、記録済みの作成者を引き継ぐ
class Slack::DocumentLinker
  def initialize(answer)
    @answer = answer
  end

  def add(urls)
    urls.each do |url|
      # 表示名は本文の一部なので保存せず、URLを仮の資料名にする
      document = Document.find_or_create_by!(url: url) { |record| record.title = url }
      AnswerDocument.find_or_create_by!(answer: @answer, document: document)
    end
  end

  # 資料そのものは、他の回答でも使われるため残す
  def remove(urls)
    @answer.answer_documents.joins(:document).where(documents: { url: urls }).destroy_all
  end
end
