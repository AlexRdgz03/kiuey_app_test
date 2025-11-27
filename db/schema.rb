# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2025_11_25_151417) do
  create_table "order_assignments", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "production_order_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["production_order_id"], name: "index_order_assignments_on_production_order_id"
    t.index ["user_id", "production_order_id"], name: "index_order_assignments_on_user_id_and_production_order_id", unique: true
    t.index ["user_id"], name: "index_order_assignments_on_user_id"
  end

  create_table "production_orders", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "type"
    t.integer "order_number"
    t.date "start_date"
    t.date "end_date"
    t.string "status"
    t.date "deadline_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "responsible_id", null: false
    t.index ["order_number"], name: "index_production_orders_on_order_number"
    t.index ["responsible_id"], name: "index_production_orders_on_responsible_id"
    t.index ["type"], name: "index_production_orders_on_type"
  end

  create_table "tasks", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "production_order_id", null: false
    t.string "description"
    t.date "due_date"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["production_order_id"], name: "index_tasks_on_production_order_id"
  end

  create_table "users", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "role"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "order_assignments", "production_orders"
  add_foreign_key "order_assignments", "users"
  add_foreign_key "production_orders", "users", column: "responsible_id"
  add_foreign_key "tasks", "production_orders"
end
