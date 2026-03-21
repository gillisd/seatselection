class BookingsController < ApplicationController
  def create
    @showtime = Showtime.find(params[:showtime_id])
    seat_ids = Array(params[:seat_ids]).flat_map { |v| v.to_s.split(",") }.map(&:to_i).reject(&:zero?)

    if seat_ids.empty?
      redirect_to showtime_path(@showtime), alert: "Please select at least one seat."
      return
    end

    ActiveRecord::Base.transaction do
      @booking = @showtime.bookings.create!(
        session_id: session.id.to_s,
        confirmed_at: Time.current
      )

      seat_ids.each do |seat_id|
        @booking.booked_seats.create!(seat_id: seat_id, showtime: @showtime)
      end
    end

    broadcast_booked_seats(@booking)
    redirect_to showtime_booking_path(@showtime, @booking), notice: "Booking confirmed!"

  rescue ActiveRecord::RecordNotUnique
    redirect_to showtime_path(@showtime), alert: "Some seats were just taken by another viewer. Please try again."
  rescue ActiveRecord::RecordInvalid
    redirect_to showtime_path(@showtime), alert: "Something went wrong. Please try again."
  end

  def show
    @showtime = Showtime.includes(:movie).find(params[:showtime_id])
    @booking = @showtime.bookings.includes(seats: []).find(params[:id])
  end

  private

  def broadcast_booked_seats(booking)
    booking.booked_seats.includes(:seat).each do |booked_seat|
      Turbo::StreamsChannel.broadcast_replace_to(
        @showtime,
        target: "seat_#{booked_seat.seat_id}",
        partial: "showtimes/seat",
        locals: { seat: booked_seat.seat, status: :booked }
      )
    end
  end
end
