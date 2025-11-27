class AddResponsibleToProductionOrders < ActiveRecord::Migration[7.2]
  def change
    add_column :production_orders, :responsible_id, :bigint, null: false

    add_foreign_key :production_orders, :users, column: :responsible_id
    add_index :production_orders, :responsible_id
  end
end
