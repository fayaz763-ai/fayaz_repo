class CreateDemos < ActiveRecord::Migration[7.1]
  def change
    create_table :demos do |t|
      t.string :name
      t.string :emailid
      t.string :doj

      t.timestamps
    end
  end
end
