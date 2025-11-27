# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

admin = User.find_or_create_by!(email: "admin_demo@example.com") do |u|
  u.name = "Admin Demo"
  u.role = "admin"
end

NormalOrder.create!(
  start_date:    Date.today - 5.days,
  end_date:      Date.today + 10.days,
  deadline_date: Date.today + 10.days,
  status:        "pending",
  responsible:   admin,
  tasks_attributes: [
    {
      description: "Corte de piezas",
      due_date: Date.today + 2.days,
      status: "pending"
    },
    {
      description: "Soldadura inicial",
      due_date: Date.today + 4.days,
      status: "finished"
    }
  ]
)

UrgentOrder.create!(
  start_date:    Date.today - 1.day,
  end_date:      Date.today + 3.days,
  deadline_date: Date.today + 3.days, # dentro de 1 semana
  status:        "pending",
  responsible:   admin,
  tasks_attributes: [
    {
      description: "Revisión eléctrica",
      due_date: Date.today + 1.day,
      status: "pending"
    },
    {
      description: "Montaje de componentes",
      due_date: Date.today + 2.days,
      status: "pending"
    }
  ]
)

UrgentOrder.create!(
  start_date:    Date.today - 10.days,
  end_date:      Date.today - 1.day,
  deadline_date: Date.today - 1.day,
  status:        "pending",
  responsible:   admin,
  tasks_attributes: [
    {
      description: "Pruebas finales",
      due_date: Date.today - 3.days, # vencida
      status: "pending"
    },
    {
      description: "Empaque",
      due_date: Date.today - 1.day,  # vencida
      status: "pending"
    }
  ]
)

