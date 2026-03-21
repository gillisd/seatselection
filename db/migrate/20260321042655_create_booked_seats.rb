class CreateBookedSeats < ActiveRecord::Migration[8.1]
  def change
    create_table :booked_seats do |t|
      t.references :booking, null: false, foreign_key: true
      t.references :seat, null: false, foreign_key: true
      t.references :showtime, null: false, foreign_key: true

      t.timestamps
    end

    add_index :booked_seats, [ :showtime_id, :seat_id ], unique: true
  end
end
