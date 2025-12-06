class ChangeExpiryDateToDatetimeInProducts < ActiveRecord::Migration[7.1]
  def up
    # Add new datetime column
    add_column :products, :expiry_at_tmp, :datetime
    # Copy existing date values to datetime at start of day
    execute <<~SQL
      UPDATE products SET expiry_at_tmp = datetime(expiry_date, 'start of day') WHERE expiry_date IS NOT NULL;
    SQL
    remove_column :products, :expiry_date
    rename_column :products, :expiry_at_tmp, :expiry_date
    add_index :products, :expiry_date
  end

  def down
    add_column :products, :expiry_date_tmp, :date
    execute <<~SQL
      UPDATE products SET expiry_date_tmp = date(expiry_date) WHERE expiry_date IS NOT NULL;
    SQL
    remove_index :products, :expiry_date
    remove_column :products, :expiry_date
    rename_column :products, :expiry_date_tmp, :expiry_date
    add_index :products, :expiry_date
  end
end

