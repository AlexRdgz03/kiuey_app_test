# test/controllers/production_orders_controller_test.rb
require "test_helper"

class ProductionOrdersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @responsible = User.create!(
      name:  "Usuario Responsable Test",
      email: "responsable_orden@test.com",
      role: "admin"
    )

    puts "@responsible ----------------------------------------"
    puts @responsible.inspect

    @production_order = NormalOrder.create!(
      start_date:    Date.today,
      end_date:      Date.today + 7.days,
      deadline_date: Date.today + 7.days,
      status:        "pending",      # o el enum que uses
      responsible_id: @responsible.id  # 👈 ESTA ES LA BUENA
    )
  end



  test "debe crear una orden de producción" do
    assert_difference("ProductionOrder.count", 1) do
      post production_orders_url, params: {
        production_order: {
          start_date:    Date.today,
          end_date:      Date.today + 10.days,
          deadline_date: Date.today + 10.days,
          status:        "pending",
          type:          "NormalOrder",
          responsible_id: @responsible.id  # 👈 ESTA ES LA BUENA
        }
      }, as: :json
    end

    assert_response :created
  end

  test "debe crear una orden de producción con tareas anidadas" do
    assert_difference(["ProductionOrder.count", "Task.count"], 1) do
      post production_orders_url, params: {
        production_order: {
          start_date:    Date.today,
          end_date:      Date.today + 10.days,
          deadline_date: Date.today + 10.days,
          status:        "pending",
          type:          "NormalOrder",
          responsible_id: @responsible.id,
          tasks_attributes: [
            {
              description: "Corte de material",
              due_date:    Date.today + 3.days,
              status:      "pending"
            }
          ]
        }
      }, as: :json
    end

    assert_response :created

    body = JSON.parse(@response.body)

    # Validamos que venga la tarea en el JSON
    assert body["tasks"].is_a?(Array)
    assert_equal 1, body["tasks"].length
    assert_equal "Corte de material", body["tasks"][0]["description"]
  end

  test "debe actualizar una orden de producción" do
    new_end_date      = Date.today + 15.days
    new_deadline_date = Date.today + 15.days

    patch production_order_url(@production_order), params: {
      production_order: {
        end_date:      new_end_date,
        deadline_date: new_deadline_date,
        status:        "pending",
        type:          "NormalOrder",
        responsible_id: @responsible.id  # 👈 ESTA ES LA BUENA
      }
    }, as: :json   # importante si tu app usa API-only

    assert_response :ok

    @production_order.reload
    assert_equal new_end_date,      @production_order.end_date
    assert_equal new_deadline_date, @production_order.deadline_date
  end


  test "debe eliminar una orden de producción" do
    assert_difference("ProductionOrder.count", -1) do
      delete production_order_url(@production_order), as: :json
    end

    assert_response :no_content
  end
end
