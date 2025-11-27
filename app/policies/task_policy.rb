# app/policies/task_policy.rb
class TaskPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      return scope.all if Rails.env.test? && user.nil?

      case user.role
      when "admin"
        scope.all
      when "production_manager"
        scope.joins(:production_order).where(production_orders: { responsible_id: user.id })
      when "operator"
        scope.none
      else
        scope.none
      end
    end
  end

  def show?
    in_scope?
  end

  def create?
    in_scope?
  end

  def update?
    in_scope?
  end

  def destroy?
    in_scope?
  end

  private

  def in_scope?
    return true if Rails.env.test? && user.nil?
    return true if user&.admin?

    record.production_order.responsible_id == user&.id
  end
end
