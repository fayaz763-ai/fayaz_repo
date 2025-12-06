require "test_helper"

class ProductCategoriesControllerTest < ActionDispatch::IntegrationTest
  def login_as(user, password: 'password')
    post login_path, params: { email: user.email, password: password }
    follow_redirect! if response.redirect?
  end

  def create_admin
    User.create!(email: 'admin_test@example.com', password: 'password', role: 'admin')
  end

  def create_user
    User.create!(email: 'user_test@example.com', password: 'password', role: 'user')
  end

  test "redirects unauthenticated users" do
    get product_categories_path
    assert_redirected_to login_path
  end

  test "non-admin cannot access index" do
    user = create_user
    login_as(user)
    get product_categories_path
    assert_redirected_to root_path
    assert_equal 'Not authorized.', flash[:alert]
  end

  test "admin sees index" do
    admin = create_admin
    login_as(admin)
    get product_categories_path
    assert_response :success
    assert_select 'h1', /Product Categories/
  end

  test "admin creates category" do
    admin = create_admin
    login_as(admin)
    assert_difference 'ProductCategory.count', 1 do
      post product_categories_path, params: { product_category: { name: 'Snacks', description: 'Snacks & light eats' } }
    end
    assert_redirected_to product_categories_path
    follow_redirect!
    assert_match 'Category created', response.body
    assert ProductCategory.find_by(name: 'Snacks')
  end

  test "admin duplicate category shows error" do
    admin = create_admin
    login_as(admin)
    ProductCategory.create!(name: 'Bread')
    assert_no_difference 'ProductCategory.count' do
      post product_categories_path, params: { product_category: { name: 'Bread' } }
    end
    assert_response :unprocessable_entity
    assert_match 'has already been taken', response.body
  end

  test "admin updates category" do
    admin = create_admin
    login_as(admin)
    cat = ProductCategory.create!(name: 'Temp')
    patch product_category_path(cat), params: { product_category: { name: 'Permanent', description: 'Updated' } }
    assert_redirected_to product_categories_path
    cat.reload
    assert_equal 'Permanent', cat.name
    assert_equal 'Updated', cat.description
  end

  test "prevent delete when category has products" do
    admin = create_admin
    login_as(admin)
    cat = ProductCategory.create!(name: 'WithProducts')
    Product.create!(name: 'Sample Prod', price: 1.0, stock: 5, product_category: cat)
    assert_no_difference 'ProductCategory.count' do
      delete product_category_path(cat)
    end
    assert_redirected_to product_categories_path
    assert_equal 'Cannot delete: category has products.', flash[:alert]
  end

  test "delete empty category" do
    admin = create_admin
    login_as(admin)
    cat = ProductCategory.create!(name: 'Removable')
    assert_difference 'ProductCategory.count', -1 do
      delete product_category_path(cat)
    end
    assert_redirected_to product_categories_path
    assert_equal 'Category deleted.', flash[:notice]
  end
end

