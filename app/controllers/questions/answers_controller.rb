# お礼や雑談を回答から外す
class Questions::AnswersController < Questions::BaseController
  before_action :set_answer

  def exclude
    @answer.update!(is_excluded: true)
    redirect_to question_path(@question), notice: "#{@answer.member.name}の返信を回答から外しました"
  end

  def restore
    @answer.update!(is_excluded: false)
    redirect_to question_path(@question), notice: "#{@answer.member.name}の返信を回答に戻しました"
  end

  private

  def set_answer
    @answer = @question.answers.find(params[:id])
  end
end
