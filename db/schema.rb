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

ActiveRecord::Schema[8.0].define(version: 2025_11_11_122012) do
  create_table "invitations", force: :cascade do |t|
    t.string "email", null: false
    t.string "token", null: false
    t.integer "municipality_id", null: false
    t.integer "inviter_id", null: false
    t.integer "role", null: false
    t.datetime "accepted_at"
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_invitations_on_email"
    t.index ["inviter_id"], name: "index_invitations_on_inviter_id"
    t.index ["municipality_id", "email"], name: "index_invitations_on_municipality_id_and_email"
    t.index ["municipality_id"], name: "index_invitations_on_municipality_id"
    t.index ["token"], name: "index_invitations_on_token", unique: true
  end

  create_table "municipalities", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.boolean "active", default: true, null: false
    t.json "settings", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_municipalities_on_name"
    t.index ["slug"], name: "index_municipalities_on_slug", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.boolean "verified", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "municipality_id"
    t.integer "role", default: 0, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["municipality_id", "role"], name: "index_users_on_municipality_id_and_role"
    t.index ["municipality_id"], name: "index_users_on_municipality_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.index ["verified"], name: "index_users_on_verified"
  end

  add_foreign_key "invitations", "municipalities"
  add_foreign_key "invitations", "users", column: "inviter_id"
  add_foreign_key "users", "municipalities"
end
