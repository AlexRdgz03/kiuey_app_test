# test/policies/production_order_policy_test.rb
require "test_helper"

class ProductionOrderPolicyTest < ActiveSupport::TestCase
  def setup
    @admin = User.create!(
      name:  "Admin User",
      email: "admin@test.com",
      role:  "admin"
    )

    @manager = User.create!(
      name:  "Production Manager",
      email: "manager@test.com",
      role:  "production_manager"
    )

    @operator = User.create!(
      name:  "Operator User",
      email: "operator@test.com",
      role:  "operator"
    )

    @other_user = User.create!(
      name:  "Otro Usuario",
      email: "other@test.com",
      role:  "operator"
    )

    @order_for_manager = NormalOrder.create!(
      start_date:    Date.today,
      end_date:      Date.today + 5.days,
      deadline_date: Date.today + 5.days,
      status:        "pending",
      responsible:   @manager
    )

    @order_for_other = NormalOrder.create!(
      start_date:    Date.today,
      end_date:      Date.today + 7.days,
      deadline_date: Date.today + 7.days,
      status:        "pending",
      responsible:   @other_user
    )

    # Orden asignada al operador vía OrderAssignment
    @order_assigned_to_operator = NormalOrder.create!(
      start_date:    Date.today,
      end_date:      Date.today + 3.days,
      deadline_date: Date.today + 3.days,
      status:        "pending",
      responsible:   @manager
    )

    OrderAssignment.create!(
      user:             @operator,
      production_order: @order_assigned_to_operator
    )
  end

  test "scope para admin incluye todas las órdenes" do
    scope = Pundit.policy_scope(@admin, ProductionOrder)

    assert_includes scope, @order_for_manager
    assert_includes scope, @order_for_other
    assert_includes scope, @order_assigned_to_operator
  end

  test "scope para production_manager incluye órdenes donde es responsable o están asignadas" do
    scope = Pundit.policy_scope(@manager, ProductionOrder)

    assert_includes scope, @order_for_manager
    refute_includes scope, @order_for_other
  end

  test "scope para operator incluye solo órdenes asignadas vía OrderAssignment" do
    scope = Pundit.policy_scope(@operator, ProductionOrder)

    assert_includes scope, @order_assigned_to_operator
    refute_includes scope, @order_for_manager
    refute_includes scope, @order_for_other
  end


  test "admin puede listar órdenes" do
    policy = ProductionOrderPolicy.new(@admin, ProductionOrder)
    assert policy.index?
  end

  test "production_manager puede listar órdenes" do
    policy = ProductionOrderPolicy.new(@manager, ProductionOrder)
    assert policy.index?
  end

  test "operator puede listar órdenes" do
    policy = ProductionOrderPolicy.new(@operator, ProductionOrder)
    assert policy.index?
  end

  test "admin puede crear órdenes" do
    policy = ProductionOrderPolicy.new(@admin, ProductionOrder.new)
    assert policy.create?
  end

  test "production_manager puede crear órdenes" do
    policy = ProductionOrderPolicy.new(@manager, ProductionOrder.new)
    assert policy.create?
  end

  test "operator NO puede crear órdenes" do
    policy = ProductionOrderPolicy.new(@operator, ProductionOrder.new)
    refute policy.create?
  end


  test "admin puede actualizar cualquier orden" do
    policy = ProductionOrderPolicy.new(@admin, @order_for_other)
    assert policy.update?
  end

  test "production_manager puede actualizar órdenes de su scope" do
    policy = ProductionOrderPolicy.new(@manager, @order_for_manager)
    assert policy.update?
  end

  test "production_manager NO puede actualizar órdenes fuera de su scope" do
    policy = ProductionOrderPolicy.new(@manager, @order_for_other)
    refute policy.update?
  end

  test "operator NO puede actualizar órdenes aunque estén en su scope" do
    policy = ProductionOrderPolicy.new(@operator, @order_assigned_to_operator)
    refute policy.update?
  end


  test "admin puede eliminar órdenes" do
    policy = ProductionOrderPolicy.new(@admin, @order_for_manager)
    assert policy.destroy?
  end

  test "production_manager puede eliminar órdenes de su scope" do
    policy = ProductionOrderPolicy.new(@manager, @order_for_manager)
    assert policy.destroy?
  end

  test "production_manager NO puede eliminar órdenes fuera de su scope" do
    policy = ProductionOrderPolicy.new(@manager, @order_for_other)
    refute policy.destroy?
  end

  test "operator NO puede eliminar órdenes" do
    policy = ProductionOrderPolicy.new(@operator, @order_assigned_to_operator)
    refute policy.destroy?
  end
end
