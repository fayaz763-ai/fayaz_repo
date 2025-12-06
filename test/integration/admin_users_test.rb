require "test_helper"

class AdminUsersTest < ActionDispatch::IntegrationTest
  def setup
    @admin = User.find_by(email: 'admin@example.com') || User.create!(email: 'admin@example.com', password: 'password', role: 'admin')
    @user  = User.find_by(email: 'user@example.com') || User.create!(email: 'user@example.com', password: 'password', role: 'user')
  end

  test "admin can access users index" do
    post login_path, params: { email: @admin.email, password: 'password' }
    follow_redirect!
    get admin_users_path
    assert_response :success
    assert_select 'h1', /Users/
  end

  test "admin can create user" do
    post login_path, params: { email: @admin.email, password: 'password' }
    assert_difference 'User.count', 1 do
      post admin_users_path, params: { user: { email: 'newuser@example.com', role: 'user', password: 'password', password_confirmation: 'password' } }
    end
    follow_redirect!
    assert_response :success
    assert_match 'User created', response.body
  end

  test "non-admin cannot access users index" do
    post login_path, params: { email: @user.email, password: 'password' }
    get admin_users_path
    assert_response :redirect
    follow_redirect!
    assert_match 'Not authorized', response.body
  end

  test "edit page shows only edit heading" do
    @admin = User.find_by(email: 'admin@example.com') || User.create!(email: 'admin@example.com', password: 'password', role: 'admin')
    post login_path, params: { email: @admin.email, password: 'password' }
    get edit_admin_user_path(@admin)
    assert_response :success
    assert_match 'Edit User', response.body
    refute_match 'New User', response.body, 'Edit page unexpectedly contains New User heading'
  end
end
