class Sale < ApplicationRecord
  belongs_to :product

  validates :quantity, numericality: { greater_than: 0, only_integer: true }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }
  validates :total_price, numericality: { greater_than_or_equal_to: 0 }
  validate :enough_stock

  before_validation :set_unit_and_total_prices, on: :create
  after_create :decrement_product_stock!
  after_destroy :restore_product_stock!

  scope :recent, -> { order(performed_at: :desc).limit(10) }

  private

  def set_unit_and_total_prices
    self.unit_price = product.price if unit_price.blank? || unit_price.zero?
    self.total_price = unit_price * quantity if quantity && unit_price
  end

  def enough_stock
    return unless product && quantity
    if quantity > product.stock
      errors.add(:quantity, 'exceeds available stock')
    end
  end

  def decrement_product_stock!
    product.with_lock do
      if product.stock < quantity
        errors.add(:base, 'Insufficient stock')
        raise ActiveRecord::Rollback
      end
      product.update!(stock: product.stock - quantity)
    end
  end

  def restore_product_stock!
    product.with_lock do
      product.update!(stock: product.stock + quantity)
    end
  end
end
