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

ActiveRecord::Schema[8.1].define(version: 2026_12_12_210000) do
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

  create_table "aquarium_species", force: :cascade do |t|
    t.integer "aquarium_id"
    t.integer "species_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "count"
    t.index ["aquarium_id"], name: "index_aquarium_species_on_aquarium_id"
    t.index ["species_id"], name: "index_aquarium_species_on_species_id"
  end

  create_table "aquariums", force: :cascade do |t|
    t.decimal "size", precision: 8, scale: 2
    t.string "water_type"
    t.string "filter"
    t.boolean "plants"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.string "substrate"
    t.boolean "public", default: true, null: false
    t.string "name"
    t.string "description"
    t.date "set_up_on"
    t.string "set_up_precision"
  end

  create_table "favourites", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "favouritable_type", null: false
    t.integer "favouritable_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["favouritable_type", "favouritable_id"], name: "index_favourites_on_favouritable"
    t.index ["user_id", "favouritable_type", "favouritable_id"], name: "index_favourites_uniqueness", unique: true
  end

  create_table "planned_species", force: :cascade do |t|
    t.integer "aquarium_id", null: false
    t.integer "species_id", null: false
    t.integer "count", default: 1, null: false
    t.string "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["aquarium_id", "species_id"], name: "index_planned_species_on_aquarium_id_and_species_id", unique: true
    t.index ["species_id"], name: "index_planned_species_on_species_id"
  end

  create_table "species", force: :cascade do |t|
    t.string "common_name"
    t.string "taxonomic_name"
    t.string "image_url"
    t.string "size"
    t.string "other_remarks"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "preferred_water"
    t.string "category", default: "fish", null: false
    t.integer "user_id"
    t.decimal "adult_length_cm", precision: 7, scale: 1
    t.decimal "min_tank_gallons", precision: 8, scale: 1
    t.index ["category"], name: "index_species_on_category"
    t.index ["user_id"], name: "index_species_on_user_id"
  end

  create_table "species_aliases", force: :cascade do |t|
    t.integer "species_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_species_aliases_on_name"
    t.index ["species_id"], name: "index_species_aliases_on_species_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "per_page", default: 25, null: false
    t.string "units", default: "us", null: false
    t.string "theme", default: "system", null: false
    t.string "default_water"
    t.boolean "scientific_names_first", default: false, null: false
    t.boolean "strict_add_search", default: false, null: false
    t.boolean "default_tank_public", default: true, null: false
    t.string "bio"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "aquarium_species", "aquariums"
  add_foreign_key "aquarium_species", "species"
  add_foreign_key "aquariums", "users"
  add_foreign_key "favourites", "users"
  add_foreign_key "planned_species", "aquariums"
  add_foreign_key "planned_species", "species"
  add_foreign_key "species", "users"
  add_foreign_key "species_aliases", "species"
end
