class Questions::DocumentsController < Questions::BaseController
  # リンクのない資料の手動追加
  def create
    @manual_document = ManualDocument.new(question: @question, **manual_document_params)

    if @manual_document.save
      redirect_to question_path(@question), notice: "資料を追加しました"
    else
      @question = Question.with_documents.find(@question.id)
      render "questions/show", status: :unprocessable_content
    end
  end

  # 資料作成者の1クリック記録
  def update
    document = Document.joins(:answers).where(answers: { question_id: @question.id }).distinct.find(params[:id])
    author_id = params.expect(document: [ :author_id ])[:author_id].presence
    document.update!(author: author_id && Member.find(author_id))
    redirect_to question_path(@question), notice: "「#{document.title}」の作成者を#{document.author&.name || "未記録"}にしました"
  end

  private

  def manual_document_params
    params.expect(manual_document: %i[answer_id title author_id url]).to_h.symbolize_keys
  end
end
