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

ActiveRecord::Schema[8.1].define(version: 2026_12_20_054053) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "appointments", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title", limit: 255, null: false
    t.datetime "scheduled_at", null: false
    t.string "institution_name", limit: 255, null: false
    t.integer "status", default: 0, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "scheduled_at"], name: "index_appointments_on_user_id_and_scheduled_at"
    t.index ["user_id"], name: "index_appointments_on_user_id"
    t.check_constraint "status = ANY (ARRAY[0, 1, 2])", name: "appointments_status_range"
  end

  create_table "checkup_results", force: :cascade do |t|
    t.bigint "medical_checkup_id", null: false
    t.string "item_name", limit: 255, null: false
    t.decimal "value", precision: 8, scale: 2, null: false
    t.string "unit", limit: 255
    t.string "judgement", limit: 255
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["medical_checkup_id", "item_name"], name: "index_checkup_results_on_medical_checkup_id_and_item_name"
    t.index ["medical_checkup_id"], name: "index_checkup_results_on_medical_checkup_id"
  end

  create_table "health_records", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.decimal "height", precision: 5, scale: 1
    t.decimal "weight", precision: 5, scale: 1
    t.decimal "body_fat_percentage", precision: 4, scale: 1
    t.integer "blood_pressure_systolic"
    t.integer "blood_pressure_diastolic"
    t.decimal "sleep_hours", precision: 4, scale: 1
    t.datetime "recorded_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "recorded_at"], name: "index_health_records_on_user_id_and_recorded_at"
    t.index ["user_id"], name: "index_health_records_on_user_id"
    t.check_constraint "blood_pressure_diastolic IS NULL OR blood_pressure_diastolic >= 30 AND blood_pressure_diastolic <= 150", name: "health_records_diastolic_range"
    t.check_constraint "blood_pressure_systolic IS NULL OR blood_pressure_systolic >= 50 AND blood_pressure_systolic <= 250", name: "health_records_systolic_range"
    t.check_constraint "body_fat_percentage IS NULL OR body_fat_percentage >= 1::numeric AND body_fat_percentage <= 70::numeric", name: "health_records_body_fat_range"
    t.check_constraint "height IS NULL OR height >= 50::numeric AND height <= 250::numeric", name: "health_records_height_range"
    t.check_constraint "sleep_hours IS NULL OR sleep_hours >= 0::numeric AND sleep_hours <= 24::numeric", name: "health_records_sleep_range"
    t.check_constraint "weight IS NULL OR weight >= 10::numeric AND weight <= 300::numeric", name: "health_records_weight_range"
  end

  create_table "medical_checkups", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.date "checkup_date", null: false
    t.string "institution_name", limit: 255, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "checkup_date"], name: "index_medical_checkups_on_user_id_and_checkup_date"
    t.index ["user_id"], name: "index_medical_checkups_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", limit: 255, null: false
    t.string "email", limit: 255, null: false
    t.string "encrypted_password", limit: 255, null: false
    t.boolean "admin", default: false, null: false
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "guest", default: false, null: false
    t.string "guest_token"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["guest_token"], name: "index_users_on_guest_token"
  end

  add_foreign_key "appointments", "users"
  add_foreign_key "checkup_results", "medical_checkups"
  add_foreign_key "health_records", "users"
  add_foreign_key "medical_checkups", "users"
end
