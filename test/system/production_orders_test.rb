require "application_system_test_case"

class ProductionOrdersTest < ApplicationSystemTestCase
  setup do
    @production_order = production_orders(:one)
  end

  test "visiting the index" do
    visit production_orders_url
    assert_selector "h1", text: "Production orders"
  end

  test "should create production order" do
    visit production_orders_url
    click_on "New production order"

    click_on "Create Production order"

    assert_text "Production order was successfully created"
    click_on "Back"
  end

  test "should update Production order" do
    visit production_order_url(@production_order)
    click_on "Edit this production order", match: :first

    click_on "Update Production order"

    assert_text "Production order was successfully updated"
    click_on "Back"
  end

  test "should destroy Production order" do
    visit production_order_url(@production_order)
    click_on "Destroy this production order", match: :first

    assert_text "Production order was successfully destroyed"
  end
end
