puts "Seeding movies..."

movies = [
  {
    title: "The Midnight Express",
    duration_minutes: 128,
    description: "A gripping thriller set aboard the last train out of Istanbul. When a mysterious passenger boards with a locked briefcase, nothing is what it seems."
  },
  {
    title: "Starfall",
    duration_minutes: 142,
    description: "In the year 2187, humanity's last colony ship encounters an impossible anomaly at the edge of known space. A visually stunning sci-fi epic."
  },
  {
    title: "The Garden of Echoes",
    duration_minutes: 96,
    description: "A retired botanist discovers that the flowers in her late husband's garden respond to music. A tender story about memory, loss, and new beginnings."
  },
  {
    title: "Velocity",
    duration_minutes: 115,
    description: "Two rival street racers must team up when they stumble onto a conspiracy that threatens their entire neighborhood. High-octane action from start to finish."
  }
]

movies.each do |attrs|
  Movie.find_or_create_by!(title: attrs[:title]) do |m|
    m.assign_attributes(attrs)
  end
end

puts "Seeding auditorium..."

rows_config = [
  { row_label: "A", seat_count: 6 },
  { row_label: "B", seat_count: 8 },
  { row_label: "C", seat_count: 10 },
  { row_label: "D", seat_count: 10 },
  { row_label: "E", seat_count: 12 },
  { row_label: "F", seat_count: 12 },
  { row_label: "G", seat_count: 14 },
  { row_label: "H", seat_count: 14 }
]

auditorium = Auditorium.find_or_create_by!(name: "Main Screen") do |a|
  a.rows_config = rows_config
end

puts "Seeding seats..."

if auditorium.seats.empty?
  rows_config.each do |row|
    (1..row[:seat_count]).each do |num|
      auditorium.seats.create!(row_label: row[:row_label], number: num)
    end
  end
end

puts "Seeding showtimes..."

base_date = Date.tomorrow

Movie.all.each do |movie|
  [ base_date, base_date + 1, base_date + 2 ].each do |date|
    [ 14, 17, 20 ].each do |hour|
      starts_at = date.in_time_zone.change(hour: hour)
      Showtime.find_or_create_by!(movie: movie, auditorium: auditorium, starts_at: starts_at)
    end
  end
end

puts "Seeding a few sample bookings..."

first_showtime = Showtime.first
if first_showtime && first_showtime.booked_seats.empty?
  seats_to_book = first_showtime.auditorium.seats.where(row_label: "D").order(:number).limit(3)
  booking = first_showtime.bookings.create!(session_id: "seed-demo", confirmed_at: Time.current)
  seats_to_book.each do |seat|
    booking.booked_seats.create!(seat: seat, showtime: first_showtime)
  end
end

puts "Done! Created #{Movie.count} movies, #{Seat.count} seats, #{Showtime.count} showtimes."
