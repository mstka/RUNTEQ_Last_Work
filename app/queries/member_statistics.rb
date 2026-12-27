# 人ごとの質問・回答の数と、作成した資料で他の人の回答を支えた貢献を集計する。
# 「回答から外す」にした返信（is_excluded）は、すべての集計に含めない。
class MemberStatistics
  DocumentSupport = Data.define(:document, :answers_count, :helped_members)

  attr_reader :member

  def initialize(member)
    @member = member
  end

  def questions_count
    @questions_count ||= member.questions.count
  end

  def answers_count
    @answers_count ||= member.answers.counted.count
  end

  # 社内での負荷割合（仮の定義）：本人の回答数 ÷ チーム全体の回答数
  def load_ratio
    @load_ratio ||= team_answers_count.zero? ? 0.0 : answers_count.fdiv(team_answers_count)
  end

  # 資料の引用回数：本人が作成した資料が、回答（本人の回答も含む）で使われた回数
  def citations_count
    @citations_count ||= AnswerDocument.where(document: member.documents).joins(:answer).merge(Answer.counted).count
  end

  # 支えた回答：本人が作成した資料が使われた回答のうち、本人以外が答えたもの。
  # 1つの回答で本人の資料が複数使われていても、1件として数える
  def supported_answers
    @supported_answers ||= Answer.counted.where.not(member_id: member.id)
                                 .where(id: AnswerDocument.where(document: member.documents).select(:answer_id))
                                 .includes(:member, :documents, :question)
                                 .order(answered_at: :desc, id: :desc).to_a
  end

  def supported_answers_count
    supported_answers.size
  end

  # 支えた件数の多い順の [ メンバー, 件数 ]
  def helped_members
    supported_answers.map(&:member).tally.sort_by { |helped, count| [ -count, helped.name ] }
  end

  # 作成した資料ごとの、支えた回答数と、その資料を使って答えた人
  def documents
    @documents ||= member.documents.recent.map do |document|
      answers = supported_answers.select { |answer| answer.documents.include?(document) }
      DocumentSupport.new(document: document, answers_count: answers.size, helped_members: answers.map(&:member).uniq)
    end
  end

  private

  def team_answers_count
    @team_answers_count ||= Answer.counted.count
  end
end
