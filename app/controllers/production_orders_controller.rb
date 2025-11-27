class ProductionOrdersController < ApplicationController
  before_action :set_production_order, only: %i[ show edit update destroy ]

  # GET /production_orders or /production_orders.json
  def index
    @q = policy_scope(ProductionOrder).ransack(params[:q])

    @production_orders = @q
                           .result(distinct: true)
                           .includes(:tasks)
                           .page(params[:page])
                           .per(25)

    render json: @production_orders.as_json(include: :tasks)
  end

  # GET /production_orders/1 or /production_orders/1.json
  def show
  end

  # GET /production_orders/new
  def new
    @production_order = ProductionOrder.new
  end

  # GET /production_orders/1/edit
  def edit
  end

  # POST /production_orders or /production_orders.json
  def create
    @production_order = order_klass.new(production_order_params)
    authorize @production_order

    if @production_order.save
      render json: @production_order.as_json(include: :tasks), status: :created
    else
      render json: {
        errors: @production_order.errors.full_messages,
        task_errors: @production_order.tasks.map { |t| t.errors.full_messages }
      }, status: :unprocessable_entity
    end
  end


  # PATCH/PUT /production_orders/1 or /production_orders/1.json
  def update
    authorize @production_order  # asumiendo que tienes before_action :set_order

    if @production_order.update(production_order_params)
      render json: @production_order.as_json(include: :tasks), status: :ok
    else
      render json: {
        errors: @production_order.errors.full_messages,
        task_errors: @production_order.tasks.map { |t| t.errors.full_messages }
      }, status: :unprocessable_entity
    end
  end

  # DELETE /production_orders/1 or /production_orders/1.json
  def destroy
    @production_order.destroy!

    respond_to do |format|
      format.html { redirect_to production_orders_path, notice: "Production order was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_production_order
      @production_order = ProductionOrder.find(params[:id])
    end

  def order_klass
    (params[:production_order] && params[:production_order][:type].presence&.constantize) || NormalOrder
  end

    # Only allow a list of trusted parameters through.
    def production_order_params
      params.require(:production_order).permit(
        :type, :start_date, :end_date, :responsible_id, :status, :deadline_date,
        tasks_attributes: [:description, :due_date, :status]
      )
    end
end
