require "application_system_test_case"

class ProductsTest < ApplicationSystemTestCase
  test "create product with expiry and location" do
    visit new_product_path
    fill_in "Name", with: "SystemTestItem"
    fill_in "Price", with: "9.99"
    fill_in "Stock", with: "15"
    fill_in "Expiry date", with: Date.today + 10
    fill_in "Location", with: "Rack Z9"
    click_on "Create Product"
    assert_text "Product created successfully"
    assert_text "SystemTestItem"
    assert_text "Rack Z9"
  end
end

