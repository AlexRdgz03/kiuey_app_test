# app/controllers/tasks_controller.rb
class TasksController < ApplicationController
  before_action :set_task, only: %i[ show update destroy ]

  def index
    tasks = policy_scope(Task)
    render json: tasks, status: :ok
  end

  def show
    authorize @task
    render json: @task, status: :ok
  end

  def create
    @task = Task.new(task_params)
    authorize @task

    if @task.save
      render json: @task, status: :created
    else
      render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    authorize @task

    if @task.update(task_params)
      render json: @task, status: :ok
    else
      render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @task
    @task.destroy
    head :no_content
  end

  private

  def set_task
    @task = Task.find(params[:id])
  end

  def task_params
    params.require(:task).permit(
      :description,
      :due_date,
      :status,
      :production_order_id
    )
  end
end
