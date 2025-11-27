class CreateProductionOrders < ActiveRecord::Migration[7.2]
  def change
    create_table :production_orders do |t|
      t.string  :type
      t.integer :order_number
      t.date    :start_date
      t.date    :end_date
      t.string  :status
      t.date    :deadline_date

      t.timestamps
    end

    add_index :production_orders, :type
    add_index :production_orders, :order_number
  end
end
