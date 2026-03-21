class BookedSeat < ApplicationRecord
  belongs_to :booking
  belongs_to :seat
  belongs_to :showtime
end
