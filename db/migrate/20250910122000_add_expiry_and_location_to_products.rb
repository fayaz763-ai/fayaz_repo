class AddExpiryAndLocationToProducts < ActiveRecord::Migration[7.1]
  def change
    add_column :products, :expiry_date, :date
    add_column :products, :location, :string
    add_index :products, :expiry_date
  end
end

