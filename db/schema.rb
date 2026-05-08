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

ActiveRecord::Schema[7.2].define(version: 2026_05_08_220844) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "categorizations", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.string "category"
    t.string "category_localized"
    t.string "subcategory"
    t.string "subcategory_localized"
    t.string "event_type"
    t.string "type_localized"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_categorizations_on_event_id"
  end

  create_table "event_store_events", force: :cascade do |t|
    t.uuid "event_id", null: false
    t.string "event_type", null: false
    t.binary "metadata"
    t.binary "data", null: false
    t.datetime "created_at", null: false
    t.datetime "valid_at"
    t.index ["created_at"], name: "index_event_store_events_on_created_at"
    t.index ["event_id"], name: "index_event_store_events_on_event_id", unique: true
    t.index ["event_type"], name: "index_event_store_events_on_event_type"
    t.index ["valid_at"], name: "index_event_store_events_on_valid_at"
  end

  create_table "event_store_events_in_streams", force: :cascade do |t|
    t.string "stream", null: false
    t.integer "position"
    t.uuid "event_id", null: false
    t.datetime "created_at", null: false
    t.index ["created_at"], name: "index_event_store_events_in_streams_on_created_at"
    t.index ["event_id"], name: "index_event_store_events_in_streams_on_event_id"
    t.index ["stream", "event_id"], name: "index_event_store_events_in_streams_on_stream_and_event_id", unique: true
    t.index ["stream", "position"], name: "index_event_store_events_in_streams_on_stream_and_position", unique: true
  end

  create_table "event_vote_counts", force: :cascade do |t|
    t.integer "event_id"
    t.integer "upvotes"
    t.integer "downvotes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_event_vote_counts_on_event_id"
  end

  create_table "events", force: :cascade do |t|
    t.bigint "external_id"
    t.string "object"
    t.string "kind"
    t.string "state"
    t.string "title"
    t.string "description"
    t.string "url"
    t.string "branded_url"
    t.string "image_link"
    t.boolean "availability", default: false
    t.string "event_organizer_id"
    t.string "event_organizer_name"
    t.integer "minimum_price_in_cents"
    t.string "minimum_price_currency"
    t.string "event_organization_id"
    t.string "event_organization_domain"
    t.datetime "startdate"
    t.datetime "enddate"
    t.jsonb "headliner_data", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_events_on_external_id", unique: true
    t.index ["startdate", "enddate"], name: "index_events_on_startdate_and_enddate"
  end

  create_table "locations", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.string "location_name"
    t.string "address_line"
    t.string "address_line_2"
    t.string "city"
    t.string "postal_code"
    t.string "country"
    t.string "country_code"
    t.string "macroregion"
    t.string "region"
    t.string "subregion"
    t.decimal "latitude"
    t.decimal "longitude"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_locations_on_event_id"
  end

  create_table "user_votes", force: :cascade do |t|
    t.string "user_id"
    t.integer "event_id"
    t.string "vote_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "event_id"], name: "index_user_votes_on_user_id_and_event_id", unique: true
  end

  add_foreign_key "categorizations", "events"
  add_foreign_key "event_store_events_in_streams", "event_store_events", column: "event_id", primary_key: "event_id"
  add_foreign_key "locations", "events"
end
