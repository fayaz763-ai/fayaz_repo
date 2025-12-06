require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "revenue sums related sales" do
    p = Product.create!(name: "Bagel", price: 2.50, stock: 100)
    Sale.create!(product: p, quantity: 4, unit_price: 2.50)
    Sale.create!(product: p, quantity: 2, unit_price: 2.50)
    assert_in_delta 15.0, p.revenue, 0.001
  end

  test "stock_value is price * stock" do
    p = Product.create!(name: "Donut", price: 1.25, stock: 40)
    assert_in_delta 50.0, p.stock_value, 0.001
  end

  test "unique name validation" do
    Product.create!(name: "Loaf", price: 3, stock: 5)
    dup = Product.new(name: "Loaf", price: 3, stock: 5)
    refute dup.valid?
    assert dup.errors[:name].any?
  end

  test "expired? returns true when past expiry_date" do
    p = Product.create!(name: "Old Bread", price: 1, stock: 1, expiry_date: Date.yesterday)
    assert p.expired?
  end

  test "expired? false when future expiry_date" do
    p = Product.create!(name: "Fresh Bread", price: 1, stock: 1, expiry_date: Date.tomorrow)
    refute p.expired?
  end

  test "location length validation" do
    p = Product.new(name: "LocationTest", price: 1, stock: 1, location: "x" * 101)
    refute p.valid?
    assert p.errors[:location].any?
  end
end
