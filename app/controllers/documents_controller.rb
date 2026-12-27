class DocumentsController < ManagerController
  before_action :set_document, only: %i[edit update destroy]

  def index
    @unrecorded_only = params[:author] == "unrecorded"
    documents = @unrecorded_only ? Document.author_unrecorded : Document.all
    @documents = documents.preload(:author).recent.page(params[:page])
    @unrecorded_count = Document.author_unrecorded.count
  end

  def edit; end

  def update
    if @document.update(document_params)
      redirect_to documents_path, notice: "資料#{@document.id}を保存しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @document.destroy!
    redirect_to documents_path, notice: "資料#{@document.id}を削除しました", status: :see_other
  end

  private

  def set_document
    @document = Document.find(params[:id])
  end

  def document_params
    params.expect(document: %i[title author_id url])
  end
end
