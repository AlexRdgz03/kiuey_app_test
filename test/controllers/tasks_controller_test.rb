# test/controllers/tasks_controller_test.rb
require "test_helper"

class TasksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @responsible = User.create!(
      name:  "Usuario Responsable Test",
      email: "responsable_task@test.com",
      role:  "admin"
    )

    @order = NormalOrder.create!(
      start_date:    Date.today,
      end_date:      Date.today + 7.days,
      deadline_date: Date.today + 7.days,
      status:        "pending",
      responsible:   @responsible
    )

    @task = Task.create!(
      production_order: @order,
      description:      "Tarea inicial",
      due_date:         Date.today + 3.days,
      status:           "pending"
    )
  end

  test "debe listar tareas" do
    get tasks_url, as: :json
    assert_response :success

    body = JSON.parse(@response.body)
    assert body.is_a?(Array)
  end

  test "debe mostrar una tarea" do
    get task_url(@task), as: :json
    assert_response :success

    body = JSON.parse(@response.body)
    assert_equal @task.id, body["id"]
  end

  test "debe crear una tarea" do
    assert_difference("Task.count", 1) do
      post tasks_url, params: {
        task: {
          production_order_id: @order.id,
          description:        "Nueva tarea",
          due_date:           Date.today + 5.days,
          status:             "pending"
        }
      }, as: :json
    end

    assert_response :created
  end

  test "debe actualizar una tarea" do
    new_description = "Tarea actualizada"

    patch task_url(@task), params: {
      task: {
        description: new_description,
        status:      "finished"
      }
    }, as: :json

    assert_response :ok

    @task.reload
    assert_equal new_description, @task.description
  end

  test "debe eliminar una tarea" do
    assert_difference("Task.count", -1) do
      delete task_url(@task), as: :json
    end

    assert_response :no_content
  end
end
