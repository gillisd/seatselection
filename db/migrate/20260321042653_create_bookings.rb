class CreateBookings < ActiveRecord::Migration[8.1]
  def change
    create_table :bookings do |t|
      t.string :session_id
      t.datetime :confirmed_at
      t.references :showtime, null: false, foreign_key: true

      t.timestamps
    end
  end
end
