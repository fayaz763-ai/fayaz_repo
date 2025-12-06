class CreateProductCategories < ActiveRecord::Migration[7.1]
  def change
    create_table :product_categories do |t|
      t.string :name, null: false
      t.string :description
      t.timestamps
    end
    add_index :product_categories, :name, unique: true

    change_table :products do |t|
      t.references :product_category, foreign_key: true
    end
  end
end

