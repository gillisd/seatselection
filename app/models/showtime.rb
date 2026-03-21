class Showtime < ApplicationRecord
  belongs_to :movie
  belongs_to :auditorium

  has_many :bookings, dependent: :destroy
  has_many :booked_seats, dependent: :destroy
end
