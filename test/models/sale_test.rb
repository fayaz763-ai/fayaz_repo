require "test_helper"

class SaleTest < ActiveSupport::TestCase
  test "creating a sale decrements product stock and sets totals" do
    p = Product.create!(name: "Cookie", price: 1.50, stock: 10)
    s = Sale.create!(product: p, quantity: 3)
    assert_in_delta 1.50, s.unit_price, 0.001
    assert_in_delta 4.50, s.total_price, 0.001
    assert_equal 7, p.reload.stock
  end

  test "destroying a sale restores stock" do
    p = Product.create!(name: "Brownie", price: 2.00, stock: 20)
    s = Sale.create!(product: p, quantity: 4)
    assert_equal 16, p.reload.stock
    assert_in_delta 8.00, p.revenue, 0.001
    s.destroy
    assert_equal 20, p.reload.stock
    assert_in_delta 0.0, p.revenue, 0.001
  end

  test "overselling is prevented" do
    p = Product.create!(name: "Baguette", price: 3.25, stock: 2)
    s = Sale.new(product: p, quantity: 5)
    refute s.valid?
    assert_includes s.errors[:quantity], 'exceeds available stock'
    assert_equal 2, p.reload.stock
  end
end

