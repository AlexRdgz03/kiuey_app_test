class Task < ApplicationRecord

  belongs_to :responsible, class_name: "User", optional: true
  belongs_to :production_order, optional: true

  enum :status, {
    pending: "Pendiente",
    finished: "Terminado"
  }

  validates :description, presence: true

  def self.ransackable_attributes(auth_object = nil)
    ["id", "description", "due_date", "status", "production_order_id", "created_at", "updated_at"]
  end

end
