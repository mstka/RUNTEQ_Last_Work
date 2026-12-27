class QuestionsController < ManagerController
  def index
    @questions = Question.with_people.recent.page(params[:page])
  end

  def show
    @question = Question.with_documents.find(params[:id])
    @manual_document = ManualDocument.new
  end

  def update
    @question = Question.with_documents.find(params[:id])
    QuestionCorrection.new(question: @question, **correction_params).save!
    redirect_to questions_path, notice: "質問#{@question.id}を保存しました"
  end

  private

  def correction_params
    params.expect(question: [ { assignee_ids: [], answerer_ids: {} } ]).to_h.symbolize_keys
  end
end
