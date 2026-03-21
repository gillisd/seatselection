class CreateSeats < ActiveRecord::Migration[8.1]
  def change
    create_table :seats do |t|
      t.string :row_label
      t.integer :number
      t.references :auditorium, null: false, foreign_key: true

      t.timestamps
    end
  end
end
