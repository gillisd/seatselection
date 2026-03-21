class Auditorium < ApplicationRecord
  has_many :showtimes, dependent: :destroy
  has_many :seats, dependent: :destroy
end
