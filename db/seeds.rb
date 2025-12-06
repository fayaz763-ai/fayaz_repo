# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
#
# Basic seed data for Bakery Manager

# Product Categories (master data)
category_names = [
  'Bread', 'Pastry', 'Cake', 'Muffin', 'Roll', 'Beverage'
]
category_names.each do |n|
  ProductCategory.find_or_create_by!(name: n)
end

# Mapping for sample products -> categories
category_map = {
  'Sourdough Loaf' => 'Bread',
  'Chocolate Croissant' => 'Pastry',
  'Blueberry Muffin' => 'Muffin',
  'Cinnamon Roll' => 'Roll'
}

products = [
  { name: 'Sourdough Loaf', price: 4.50, stock: 30, expiry_date: Date.current + 5.days, location: 'Rack A1' },
  { name: 'Chocolate Croissant', price: 2.75, stock: 50, expiry_date: Date.current + 2.days, location: 'Rack B2' },
  { name: 'Blueberry Muffin', price: 2.25, stock: 40, expiry_date: Date.current + 1.day, location: 'Rack B3' },
  { name: 'Cinnamon Roll', price: 3.10, stock: 25, expiry_date: Date.current - 1.day, location: 'Rack C1' }
]
products.each do |attrs|
  p = Product.find_or_initialize_by(name: attrs[:name])
  p.price = attrs[:price]
  p.stock = attrs[:stock]
  p.expiry_date = attrs[:expiry_date]
  p.location = attrs[:location]
  cat_name = category_map[p.name]
  p.product_category = ProductCategory.find_by(name: cat_name) if cat_name
  p.save!
end

puts "Seeded #{Product.count} products with expiry, location, and categories"

# Seed default users
if defined?(User)
  # Normalize existing emails (dev convenience)
  User.find_each do |u|
    norm = u.email.to_s.strip.downcase
    u.update_columns(email: norm) if u.email != norm
  end

  admin = User.find_or_initialize_by(email: 'admin@example.com')
  if admin.new_record? || admin.password_digest.blank?
    admin.password = 'password'
    admin.role = 'admin'
    admin.save!
    puts 'Created admin@example.com / password'
  else
    # ensure role remains admin
    admin.update!(role: 'admin') unless admin.role == 'admin'
  end

  user = User.find_or_initialize_by(email: 'user@example.com')
  if user.new_record? || user.password_digest.blank?
    user.password = 'password'
    user.role = 'user'
    user.save!
    puts 'Created user@example.com / password'
  end
end
