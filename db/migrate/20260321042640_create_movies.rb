class CreateMovies < ActiveRecord::Migration[8.1]
  def change
    create_table :movies do |t|
      t.string :title
      t.string :poster_url
      t.integer :duration_minutes
      t.text :description

      t.timestamps
    end
  end
end
