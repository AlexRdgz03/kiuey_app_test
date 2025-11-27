class CreateOrderAssignments < ActiveRecord::Migration[7.2]
  def change
    create_table :order_assignments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :production_order, null: false, foreign_key: true

      t.timestamps
    end

    add_index :order_assignments, [:user_id, :production_order_id], unique: true
  end
end
