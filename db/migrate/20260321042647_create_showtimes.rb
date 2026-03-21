class CreateShowtimes < ActiveRecord::Migration[8.1]
  def change
    create_table :showtimes do |t|
      t.datetime :starts_at
      t.references :movie, null: false, foreign_key: true
      t.references :auditorium, null: false, foreign_key: true

      t.timestamps
    end
  end
end
