class User < ApplicationRecord

  has_many :responsible_orders,
           class_name: "ProductionOrder",
           foreign_key: :responsible_id,
           inverse_of: :responsible

  has_many :order_assignments
  has_many :assigned_orders, through: :order_assignments, source: :production_order

  enum :role, {
    admin: "admin",
    production_manager: "production_manager",
    operator: "operator"
  }


  def admin?
    role == "admin"
  end

  def production_manager?
    role == "production_manager"
  end

  def operator?
    role == "operator"
  end

end
