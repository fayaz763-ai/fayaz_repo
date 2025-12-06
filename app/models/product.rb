class Product < ApplicationRecord
  belongs_to :product_category, optional: true
  has_many :sales, dependent: :destroy
  has_one_attached :image

  validates :name, presence: true, uniqueness: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, numericality: { greater_than_or_equal_to: 0, only_integer: true }
  validates :location, length: { maximum: 100 }, allow_blank: true

  scope :low_stock, ->(threshold = 5) { where('stock < ?', threshold) }
  scope :by_name, -> { order(:name) }
  scope :expiring_soon, ->(days = 7) { where(expiry_date: Time.current..(Time.current + days.days)) if column_names.include?('expiry_date') }
  scope :with_expiry_from, ->(date) { where('expiry_date >= ?', date) if date }
  scope :with_expiry_to,   ->(date) { where('expiry_date <= ?', date) if date }
  scope :stock_below,      ->(threshold) { where('stock < ?', threshold) if threshold }
  scope :name_contains,    ->(q) { where('name LIKE ?', "%#{q}%") if q.present? }

  def revenue
    sales.sum(:total_price)
  end

  def stock_value
    stock * price
  end

  def expired?
    expiry_date.present? && expiry_date < Time.current
  end

  def image_variant(size = [300, 300])
    return unless image.attached?

    image.variant(resize_to_limit: size).processed
  end

  require 'csv'
  def self.to_csv(rel = all)
    headers = %w[id name category price stock location expiry_date revenue stock_value image_filename created_at updated_at]
    CSV.generate(headers: true) do |csv|
      csv << headers
      rel.includes(:product_category).find_each do |p|
        csv << [
          p.id,
          p.name,
          (p.product_category&.name),
          p.price,
          p.stock,
          p.location,
          (p.expiry_date&.strftime('%Y-%m-%d')),
          p.revenue,
          p.stock_value,
          (p.image.attached? ? p.image.filename.to_s : nil),
          p.created_at,
          p.updated_at
        ]
      end
    end
  end
end
