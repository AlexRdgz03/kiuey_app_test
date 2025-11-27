class Api::V1::ProductionOrdersController < ApplicationController
  def monthly_summary
    authorize ProductionOrder

    # Respetar lo que cada rol puede ver
    scope = policy_scope(ProductionOrder)

    today = Date.current
    start_of_month = today.beginning_of_month
    end_of_month   = today.end_of_month

    starting_this_month_count = scope.starting_in_month(today).count
    urgent_deadline_this_month_count = scope.urgent_with_deadline_in_month(today).count

    render json: {
      month: today.strftime("%Y-%m"),
      starting_this_month: starting_this_month_count,
      urgent_deadline_this_month: urgent_deadline_this_month_count
    }, status: :ok
  end

  def urgent_with_task_stats
    authorize ProductionOrder

    base_scope = policy_scope(ProductionOrder)

    orders = base_scope.urgent.with_task_stats

    data = orders.map do |order|
      {
        id:                         order.id,
        order_number:               order.order_number,
        type:                       order.type,
        status:                     order.status,
        start_date:                 order.start_date,
        end_date:                   order.end_date,
        deadline_date:              order.deadline_date,
        responsible_id:             order.responsible_id,
        last_pending_task_due_date: order.read_attribute(:last_pending_task_due_date),
        pending_tasks_count:        order.read_attribute(:pending_tasks_count).to_i,
        completed_tasks_count:      order.read_attribute(:completed_tasks_count).to_i,
        completed_percentage:       order.read_attribute(:completed_percentage).to_f
      }
    end

    render json: data, status: :ok
  end

  def urgent_with_overdue_tasks
    authorize ProductionOrder

    base_scope = policy_scope(ProductionOrder)
    today      = Date.current

    orders = base_scope
               .urgent
               .joins(:tasks)
               .where(tasks: { status: "pending" })
               .where("tasks.due_date < ?", today)
               .select(<<~SQL)
                 production_orders.*,
                 MIN(tasks.due_date) AS first_overdue_task_due_date,
                 MAX(tasks.due_date) AS last_overdue_task_due_date,
                 COUNT(tasks.id)     AS overdue_pending_tasks_count
               SQL
               .group("production_orders.id")

    data = orders.map do |order|
      {
        id:                            order.id,
        order_number:                  order.order_number,
        type:                          order.type,
        status:                        order.status,
        start_date:                    order.start_date,
        end_date:                      order.end_date,
        deadline_date:                 order.deadline_date,
        responsible_id:                order.responsible_id,
        first_overdue_task_due_date:   order.read_attribute(:first_overdue_task_due_date),
        last_overdue_task_due_date:    order.read_attribute(:last_overdue_task_due_date),
        overdue_pending_tasks_count:   order.read_attribute(:overdue_pending_tasks_count).to_i
      }
    end

    render json: data, status: :ok
  end

  def dashboard
    authorize ProductionOrder

    scope = policy_scope(ProductionOrder)
    today = Date.current

    starting_this_month_count =
      scope.starting_in_month(today).count

    urgent_deadline_this_month_count =
      scope.urgent_with_deadline_in_month(today).count

    monthly_summary = {
      month:                      today.strftime("%Y-%m"),
      starting_this_month:        starting_this_month_count,
      urgent_deadline_this_month: urgent_deadline_this_month_count
    }

    urgent_with_stats = scope
                          .urgent
                          .with_task_stats

    urgent_with_stats_data = urgent_with_stats.map do |order|
      {
        id:                         order.id,
        order_number:               order.order_number,
        type:                       order.type,
        status:                     order.status,
        start_date:                 order.start_date,
        end_date:                   order.end_date,
        deadline_date:              order.deadline_date,
        responsible_id:             order.responsible_id,
        last_pending_task_due_date: order.read_attribute(:last_pending_task_due_date),
        pending_tasks_count:        order.read_attribute(:pending_tasks_count).to_i,
        completed_tasks_count:      order.read_attribute(:completed_tasks_count).to_i,
        completed_percentage:       order.read_attribute(:completed_percentage).to_f
      }
    end

    overdue_orders = scope.urgent.joins(:tasks).where(tasks: { status: "pending" }).where("tasks.due_date < ?", today)
                       .select(<<~SQL)
                         production_orders.*,
                         MIN(tasks.due_date) AS first_overdue_task_due_date,
                         MAX(tasks.due_date) AS last_overdue_task_due_date,
                         COUNT(tasks.id)     AS overdue_pending_tasks_count
                       SQL
                       .group("production_orders.id")

    overdue_orders_data = overdue_orders.map do |order|
      {
        id:                          order.id,
        order_number:                order.order_number,
        type:                        order.type,
        status:                      order.status,
        start_date:                  order.start_date,
        end_date:                    order.end_date,
        deadline_date:               order.deadline_date,
        responsible_id:              order.responsible_id,
        first_overdue_task_due_date: order.read_attribute(:first_overdue_task_due_date),
        last_overdue_task_due_date:  order.read_attribute(:last_overdue_task_due_date),
        overdue_pending_tasks_count: order.read_attribute(:overdue_pending_tasks_count).to_i
      }
    end

    render json: {
      monthly_summary:             monthly_summary,
      urgent_with_task_stats:      urgent_with_stats_data,
      urgent_with_overdue_tasks:   overdue_orders_data
    }, status: :ok
  end

end
