class Booking < ApplicationRecord
  belongs_to :showtime

  has_many :booked_seats, dependent: :destroy
  has_many :seats, through: :booked_seats
end
