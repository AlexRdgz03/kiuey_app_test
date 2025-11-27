class ProductionOrder < ApplicationRecord
  before_create :assign_order_number

  belongs_to :responsible, class_name: "User"

  has_many :tasks, dependent: :destroy
  has_many :order_assignments, dependent: :destroy


  accepts_nested_attributes_for :tasks, allow_destroy: true

  enum :status, {
    pending: "Pendiente",
    finished: "Terminado",
    cancelled: "Cancelado"
  }

  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "deadline_date", "end_date", "id", "order_number", "responsible_id", "start_date", "status", "type", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["tasks"]
  end



  scope :starting_in_month, ->(date) {
    where(start_date: date.beginning_of_month..date.end_of_month)
  }

  scope :urgent_with_deadline_in_month, ->(date) {
    where(type: "UrgentOrder", deadline_date: date.beginning_of_month..date.end_of_month)
  }

  scope :urgent, -> { where(type: "UrgentOrder") }

  scope :with_task_stats, -> {
    left_joins(:tasks)
      .select(<<~SQL)
        production_orders.*,
        -- última fecha de tarea pendiente (por ejemplo, due_date más lejana)
        MAX(CASE WHEN tasks.status = 'pending' THEN tasks.due_date END) AS last_pending_task_due_date,
        -- cuántas tareas pendientes
        SUM(CASE WHEN tasks.status = 'pending' THEN 1 ELSE 0 END) AS pending_tasks_count,
        -- cuántas tareas completadas
        SUM(CASE WHEN tasks.status = 'completed' THEN 1 ELSE 0 END) AS completed_tasks_count,
        -- porcentaje de tareas completadas
        CASE
          WHEN COUNT(tasks.id) = 0 THEN 0
          ELSE (SUM(CASE WHEN tasks.status = 'completed' THEN 1 ELSE 0 END) * 100.0 / COUNT(tasks.id))
        END AS completed_percentage
      SQL
      .group("production_orders.id")
  }

  scope :urgent_with_overdue_pending_tasks, ->(date = Date.current) {
    joins(:tasks).where(type: "UrgentOrder").where(tasks: { status: "pending" }).where("tasks.due_date < ?", date).distinct
  }

  def assign_order_number
    last_number = self.class.where(type: self.type).maximum(:order_number) || 0
    self.order_number = last_number + 1
  end
end
