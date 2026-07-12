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

ActiveRecord::Schema[7.2].define(version: 2026_07_12_191923) do
  create_table "garages", force: :cascade do |t|
    t.string "name", null: false
    t.string "address"
    t.integer "capacity", null: false
    t.integer "ev_spots", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "parking_sessions", force: :cascade do |t|
    t.integer "garage_id", null: false
    t.integer "vehicle_id", null: false
    t.datetime "entered_at", null: false
    t.datetime "exited_at"
    t.integer "status", default: 0, null: false
    t.integer "amount_cents"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["garage_id", "status"], name: "index_parking_sessions_on_garage_id_and_status"
    t.index ["garage_id"], name: "index_parking_sessions_on_garage_id"
    t.index ["vehicle_id"], name: "index_parking_sessions_on_vehicle_id"
  end

  create_table "rates", force: :cascade do |t|
    t.integer "garage_id", null: false
    t.string "name", null: false
    t.integer "hourly_cents", null: false
    t.integer "daily_max_cents"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["garage_id", "active"], name: "index_rates_on_garage_id_and_active"
    t.index ["garage_id"], name: "index_rates_on_garage_id"
  end

  create_table "vehicles", force: :cascade do |t|
    t.string "license_plate", null: false
    t.boolean "ev", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["license_plate"], name: "index_vehicles_on_license_plate", unique: true
  end

  add_foreign_key "parking_sessions", "garages"
  add_foreign_key "parking_sessions", "vehicles"
  add_foreign_key "rates", "garages"
end
