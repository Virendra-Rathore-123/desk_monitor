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

ActiveRecord::Schema[7.1].define(version: 2026_07_03_121400) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admins", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admins_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admins_on_reset_password_token", unique: true
  end

  create_table "cameras", force: :cascade do |t|
    t.string "name", null: false
    t.string "location", null: false
    t.string "rtsp_url", null: false
    t.string "status", default: "online", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "desk_assignments", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.bigint "desk_id", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["desk_id"], name: "index_desk_assignments_on_desk_id"
    t.index ["employee_id"], name: "index_active_desk_assignments_on_employee_id", unique: true, where: "(active = true)"
    t.index ["employee_id"], name: "index_desk_assignments_on_employee_id"
  end

  create_table "desks", force: :cascade do |t|
    t.string "desk_name", null: false
    t.bigint "camera_id", null: false
    t.jsonb "polygon_coordinates", default: [], null: false
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["camera_id"], name: "index_desks_on_camera_id"
  end

  create_table "detections", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.bigint "camera_id", null: false
    t.bigint "desk_id", null: false
    t.string "status", null: false
    t.decimal "confidence", precision: 5, scale: 4, null: false
    t.datetime "detected_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["camera_id"], name: "index_detections_on_camera_id"
    t.index ["desk_id"], name: "index_detections_on_desk_id"
    t.index ["employee_id"], name: "index_detections_on_employee_id"
  end

  create_table "employees", force: :cascade do |t|
    t.string "name"
    t.string "employee_id"
    t.string "email"
    t.string "department"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "attendance_status", default: "away", null: false
    t.datetime "last_seen_at"
    t.index ["email"], name: "index_employees_on_email", unique: true
    t.index ["employee_id"], name: "index_employees_on_employee_id", unique: true
  end

  create_table "jwt_denylists", force: :cascade do |t|
    t.string "jti"
    t.datetime "exp"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["jti"], name: "index_jwt_denylists_on_jti"
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "employee_id"
    t.string "message", null: false
    t.string "notification_type", default: "attendance", null: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_notifications_on_employee_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "desk_assignments", "desks"
  add_foreign_key "desk_assignments", "employees"
  add_foreign_key "desks", "cameras"
  add_foreign_key "detections", "cameras"
  add_foreign_key "detections", "desks"
  add_foreign_key "detections", "employees"
  add_foreign_key "notifications", "employees"
end
