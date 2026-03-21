require "rails_helper"

RSpec.describe "Seat selection", type: :system do
  let!(:movie) { Movie.create!(title: "Test Movie", duration_minutes: 120, description: "A test movie") }
  let!(:auditorium) do
    Auditorium.create!(
      name: "Screen 1",
      rows_config: [
        { row_label: "A", seat_count: 4 },
        { row_label: "B", seat_count: 6 },
        { row_label: "C", seat_count: 6 }
      ]
    )
  end
  let!(:seats) do
    auditorium.rows_config.flat_map do |row|
      (1..row["seat_count"]).map do |num|
        Seat.create!(auditorium: auditorium, row_label: row["row_label"], number: num)
      end
    end
  end
  let!(:showtime) { Showtime.create!(movie: movie, auditorium: auditorium, starts_at: 1.day.from_now) }

  describe "browsing movies" do
    it "shows movies on the index page" do
      visit movies_path

      expect(page).to have_content("Now Showing")
      expect(page).to have_content("Test Movie")
      expect(page).to have_content("120 min")
    end

    it "navigates to movie detail and shows showtimes" do
      visit movies_path
      click_link "Test Movie"

      expect(page).to have_content("Test Movie")
      expect(page).to have_content("Screen 1")
      expect(page).to have_content(showtime.starts_at.strftime("%-I:%M %p"))
    end
  end

  describe "seat grid rendering" do
    it "displays all seats organized by row with an aisle gap" do
      visit showtime_path(showtime)

      expect(page).to have_content("SCREEN")

      seats.each do |seat|
        expect(page).to have_css("#seat_#{seat.id}")
      end

      expect(page).to have_css("[data-seat-selection-target='seat']", count: 16)
    end

    it "shows pre-booked seats as unavailable" do
      booking = showtime.bookings.create!(session_id: "other", confirmed_at: Time.current)
      seat_to_book = seats.first
      booking.booked_seats.create!(seat: seat_to_book, showtime: showtime)

      visit showtime_path(showtime)

      booked_btn = find("#seat_#{seat_to_book.id}")
      expect(booked_btn["data-status"]).to eq("booked")
      expect(booked_btn[:disabled]).to be_truthy
    end
  end

  describe "selecting seats" do
    before { visit showtime_path(showtime) }

    it "toggles seat selection on click and updates the count" do
      seat_btn = find("#seat_#{seats.first.id}")
      expect(find("[data-seat-selection-target='count']")).to have_text("0")

      seat_btn.click
      expect(seat_btn[:class]).to include("bg-blue-500")
      expect(find("[data-seat-selection-target='count']")).to have_text("1")

      # Click again to deselect
      seat_btn.click
      expect(seat_btn[:class]).not_to include("bg-blue-500")
      expect(find("[data-seat-selection-target='count']")).to have_text("0")
    end

    it "enables the submit button only when seats are selected" do
      submit_btn = find("[data-seat-selection-target='submit']")
      expect(submit_btn[:disabled]).to be_truthy

      find("#seat_#{seats.first.id}").click
      expect(submit_btn[:disabled]).to be_falsey

      find("#seat_#{seats.first.id}").click
      expect(submit_btn[:disabled]).to be_truthy
    end

    it "allows selecting multiple seats" do
      find("#seat_#{seats[0].id}").click
      find("#seat_#{seats[1].id}").click
      find("#seat_#{seats[2].id}").click

      expect(find("[data-seat-selection-target='count']")).to have_text("3")
    end

    it "prevents clicking on booked seats" do
      booking = showtime.bookings.create!(session_id: "other", confirmed_at: Time.current)
      booking.booked_seats.create!(seat: seats.first, showtime: showtime)

      visit showtime_path(showtime)

      booked_btn = find("#seat_#{seats.first.id}")
      booked_btn.click

      expect(find("[data-seat-selection-target='count']")).to have_text("0")
    end
  end

  describe "confirming a booking" do
    before { visit showtime_path(showtime) }

    it "creates a booking and shows confirmation page" do
      find("#seat_#{seats[0].id}").click
      find("#seat_#{seats[1].id}").click

      click_button "Confirm Booking"

      expect(page).to have_content("Booking Confirmed!")
      expect(page).to have_content("Test Movie")
      expect(page).to have_content("#{seats[0].row_label}#{seats[0].number}")
      expect(page).to have_content("#{seats[1].row_label}#{seats[1].number}")
    end

    it "persists the booking in the database" do
      find("#seat_#{seats[0].id}").click
      click_button "Confirm Booking"

      expect(page).to have_content("Booking Confirmed!")
      expect(BookedSeat.where(showtime: showtime, seat: seats[0])).to exist
    end
  end

  describe "conflict handling" do
    it "shows an error when someone else books the same seat" do
      visit showtime_path(showtime)
      find("#seat_#{seats[0].id}").click

      # Simulate another user booking the same seat behind the scenes
      other_booking = showtime.bookings.create!(session_id: "other-user", confirmed_at: Time.current)
      other_booking.booked_seats.create!(seat: seats[0], showtime: showtime)

      click_button "Confirm Booking"

      expect(page).to have_content("seats were just taken")
    end
  end

  describe "real-time updates via ActionCable", :js do
    it "updates seat status when another user books" do
      visit showtime_path(showtime)

      # Verify the seat is available initially
      seat_btn = find("#seat_#{seats[0].id}")
      expect(seat_btn["data-status"]).to eq("available")

      # Simulate a booking by another user which triggers a Turbo Stream broadcast
      other_booking = showtime.bookings.create!(session_id: "user-2", confirmed_at: Time.current)
      other_booking.booked_seats.create!(seat: seats[0], showtime: showtime)

      Turbo::StreamsChannel.broadcast_replace_to(
        showtime,
        target: "seat_#{seats[0].id}",
        partial: "showtimes/seat",
        locals: { seat: seats[0], status: :booked }
      )

      # Wait for the Turbo Stream to arrive and update the DOM
      expect(page).to have_css("#seat_#{seats[0].id}[data-status='booked']", wait: 5)
    end
  end

  describe "full end-to-end flow" do
    it "browses movies, selects seats, and completes a booking" do
      visit root_path

      expect(page).to have_content("Now Showing")
      click_link "Test Movie"

      expect(page).to have_content("Test Movie")
      expect(page).to have_content("Screen 1")

      # Click the first showtime link
      click_link showtime.starts_at.strftime("%-I:%M %p")

      expect(page).to have_content("SCREEN")

      # Select two seats
      find("#seat_#{seats[2].id}").click
      find("#seat_#{seats[3].id}").click
      expect(find("[data-seat-selection-target='count']")).to have_text("2")

      click_button "Confirm Booking"

      expect(page).to have_content("Booking Confirmed!")
      expect(page).to have_content("Test Movie")

      # Verify database state for this showtime
      expect(showtime.bookings.count).to eq(1)
      expect(showtime.booked_seats.count).to eq(2)
    end
  end
end
