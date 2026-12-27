class Document < ApplicationRecord
  URL_MAX_LENGTH = 2_000

  belongs_to :author, class_name: "Member", optional: true
  has_many :answer_documents, dependent: :destroy
  has_many :answers, through: :answer_documents

  normalizes :title, with: ->(value) { value.strip }
  normalizes :url, with: ->(value) { value.strip.presence }

  validates :title, presence: true
  validates :url, uniqueness: true, length: { maximum: URL_MAX_LENGTH }, allow_nil: true
  validate :url_must_be_web_address

  scope :recent, -> { order(created_at: :desc, id: :desc) }
  scope :author_unrecorded, -> { where(author_id: nil) }

  def self.web_url?(url)
    uri = URI.parse(url.to_s)
    uri.is_a?(URI::HTTP) && uri.host.present?
  rescue URI::InvalidURIError
    false
  end

  # httpとhttpsだけをリンクにし、javascript:などの危険なURLを開かせない
  def linkable?
    self.class.web_url?(url)
  end

  private

  def url_must_be_web_address
    errors.add(:url, :invalid_web_address) if url.present? && !linkable?
  end
end
