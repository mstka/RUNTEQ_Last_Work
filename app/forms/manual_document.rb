# 口頭やリンクなしの回答でも、支えた人を記録できるようにする
class ManualDocument
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :answer_id, :integer
  attribute :title, :string
  attribute :author_id, :integer
  attribute :url, :string

  attr_accessor :question

  validates :title, presence: true
  validate :answer_must_belong_to_question
  validate :author_must_exist

  def save
    return false if invalid?

    document = find_or_build_document
    if document.save
      AnswerDocument.find_or_create_by!(answer: answer, document: document)
      true
    else
      document.errors.each { |error| errors.import(error) if error.attribute == :url }
      false
    end
  end

  private

  def answer
    @answer ||= question.answers.find_by(id: answer_id)
  end

  # 同じリンクは同じ資料として扱い、記録済みの資料名と作成者を引き継ぐ
  def find_or_build_document
    document = Document.find_by(url: url) if url.present?
    document ||= Document.new(title: title, url: url)
    document.author_id ||= author_id
    document
  end

  def answer_must_belong_to_question
    errors.add(:answer_id, :required) if answer.nil?
  end

  def author_must_exist
    errors.add(:author_id, :invalid) if author_id.present? && !Member.exists?(author_id)
  end
end
