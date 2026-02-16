class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.string :category, null: false
      t.integer :stock, null: false
      t.decimal :price, null: false, precision: 10, scale: 2
      t.boolean :is_active, default: true, null: false

      t.timestamps
    end
  end
end
