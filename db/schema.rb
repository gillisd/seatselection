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

ActiveRecord::Schema[8.1].define(version: 2026_03_21_042655) do
  create_table "auditoria", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.json "rows_config"
    t.datetime "updated_at", null: false
  end

  create_table "booked_seats", force: :cascade do |t|
    t.integer "booking_id", null: false
    t.datetime "created_at", null: false
    t.integer "seat_id", null: false
    t.integer "showtime_id", null: false
    t.datetime "updated_at", null: false
    t.index ["booking_id"], name: "index_booked_seats_on_booking_id"
    t.index ["seat_id"], name: "index_booked_seats_on_seat_id"
    t.index ["showtime_id", "seat_id"], name: "index_booked_seats_on_showtime_id_and_seat_id", unique: true
    t.index ["showtime_id"], name: "index_booked_seats_on_showtime_id"
  end

  create_table "bookings", force: :cascade do |t|
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.string "session_id"
    t.integer "showtime_id", null: false
    t.datetime "updated_at", null: false
    t.index ["showtime_id"], name: "index_bookings_on_showtime_id"
  end

  create_table "movies", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "duration_minutes"
    t.string "poster_url"
    t.string "title"
    t.datetime "updated_at", null: false
  end

  create_table "seats", force: :cascade do |t|
    t.integer "auditorium_id", null: false
    t.datetime "created_at", null: false
    t.integer "number"
    t.string "row_label"
    t.datetime "updated_at", null: false
    t.index ["auditorium_id"], name: "index_seats_on_auditorium_id"
  end

  create_table "showtimes", force: :cascade do |t|
    t.integer "auditorium_id", null: false
    t.datetime "created_at", null: false
    t.integer "movie_id", null: false
    t.datetime "starts_at"
    t.datetime "updated_at", null: false
    t.index ["auditorium_id"], name: "index_showtimes_on_auditorium_id"
    t.index ["movie_id"], name: "index_showtimes_on_movie_id"
  end

  add_foreign_key "booked_seats", "bookings"
  add_foreign_key "booked_seats", "seats"
  add_foreign_key "booked_seats", "showtimes"
  add_foreign_key "bookings", "showtimes"
  add_foreign_key "seats", "auditoria"
  add_foreign_key "showtimes", "auditoria"
  add_foreign_key "showtimes", "movies"
end
