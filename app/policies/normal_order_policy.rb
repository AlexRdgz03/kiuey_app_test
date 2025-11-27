class ProductionOrderPolicy < ApplicationPolicy
  # Scope: qué registros puede ver cada rol
  class Scope < Scope
    def resolve
      case user.role
      when "admin"
        scope.all
      when "production_manager", "operator"
        scope
          .left_joins(:order_assignments)
          .where(
            "production_orders.responsible_id = :uid OR order_assignments.user_id = :uid",
            uid: user.id
          )
          .distinct
      else
        scope.none
      end
    end
  end

  # Permisos

  # Todos los roles definidos pueden listar SI están autenticados
  def index?
    admin? || manager? || operator?
  end

  # Puede ver si está dentro de su scope
  def show?
    in_scope?
  end

  # Crear:
  #   Admin  ✅
  #   Responsable producción ✅
  #   Operario ❌
  def create?
    admin? || manager?
  end

  # Actualizar:
  #   Admin ✅
  #   Responsable producción ✅ (solo en órdenes de su scope)
  #   Operario ❌
  def update?
    admin? || (manager? && in_scope?)
  end

  # Eliminar:
  #   Admin ✅
  #   Responsable producción ✅ (solo en órdenes de su scope)
  #   Operario ❌
  def destroy?
    admin? || (manager? && in_scope?)
  end

  private

  def admin?
    user&.admin?
  end

  def manager?
    user&.production_manager?
  end

  def operator?
    user&.operator?
  end

  def in_scope?
    return false if user.nil?
    return true if admin?

    # Responsable de la orden o asignado vía OrderAssignment
    record.responsible_id == user.id ||
      record.order_assignments.exists?(user_id: user.id)
  end
end
