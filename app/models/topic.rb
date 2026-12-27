class Topic < ApplicationRecord
  has_many :questions, dependent: :nullify

  normalizes :name, with: ->(value) { value.squish }

  validates :name, presence: true, uniqueness: true, length: { maximum: 50 }
end
