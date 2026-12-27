# 質問詳細から行う訂正の共通処理
class Questions::BaseController < ManagerController
  before_action :set_question

  private

  def set_question
    @question = Question.find(params[:question_id])
  end
end
