# test/controllers/api/v1/production_orders_controller_test.rb
require "test_helper"

class Api::V1::ProductionOrdersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = User.create!(
      name:  "Admin User",
      email: "admin@test.com",
      role:  "admin"
    )

    # Mes actual
    today = Date.current
    start_of_month = today.beginning_of_month
    end_of_month   = today.end_of_month

    # Orden normal que inicia este mes
    @normal_this_month = NormalOrder.create!(
      start_date:    start_of_month + 1.day,
      end_date:      start_of_month + 10.days,
      deadline_date: start_of_month + 10.days,
      status:        "pending",
      responsible:   @admin
    )

    # Orden urgente con deadline este mes
    @urgent_deadline_this_month = UrgentOrder.create!(
      start_date:    start_of_month + 2.days,
      end_date:      start_of_month + 5.days,
      deadline_date: end_of_month - 1.day,
      status:        "pending",
      responsible:   @admin
    )

    # Orden que NO debe contar (otro mes)
    @urgent_next_month = UrgentOrder.create!(
      start_date:    end_of_month + 2.days,
      end_date:      end_of_month + 5.days,
      deadline_date: end_of_month + 5.days,
      status:        "pending",
      responsible:   @admin
    )
  end

  test "monthly_summary regresa conteos del mes actual" do
    get monthly_summary_api_v1_production_orders_url, as: :json
    assert_response :success

    body = JSON.parse(@response.body)

    # Debe contar 1 que inicia este mes (la NormalOrder)
    assert_equal 1, body["starting_this_month"]

    # Debe contar 1 urgente con deadline este mes (la UrgentOrder en rango)
    assert_equal 1, body["urgent_deadline_this_month"]
  end
end
