class ShowtimesController < ApplicationController
  def show
    @showtime = Showtime.includes(:movie, auditorium: :seats).find(params[:id])
    @booked_seat_ids = BookedSeat.where(showtime: @showtime).pluck(:seat_id).to_set
    @seats_by_row = @showtime.auditorium.seats.order(:row_label, :number).group_by(&:row_label)
  end
end
