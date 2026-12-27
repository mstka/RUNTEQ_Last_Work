module QuestionsHelper
  SUMMARY_LENGTH = 40

  # ファイルだけの投稿など、本文がない質問もある
  def question_content(question)
    question.content.presence || "本文はありません"
  end

  # 一覧では、本文の始めだけを1行で表示する
  def question_summary(question)
    truncate(question_content(question).squish, length: SUMMARY_LENGTH)
  end
end
