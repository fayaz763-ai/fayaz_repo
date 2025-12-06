class ProductCategory < ApplicationRecord
  has_many :products, dependent: :nullify
  validates :name, presence: true, uniqueness: { case_sensitive: false }, length: { maximum: 80 }
  scope :alphabetical, -> { order(:name) }
end

