# Idempotent sample data for manual API testing.

puts "Seeding users..."
admin = User.find_or_create_by!(email: "admin@meetingrooms.test") do |user|
  user.name = "System Admin"
  user.department = "Operations"
  user.max_capacity_allowed = 100
  user.is_admin = true
end

product_user = User.find_or_create_by!(email: "ana@meetingrooms.test") do |user|
  user.name = "Ana Product"
  user.department = "Product"
  user.max_capacity_allowed = 8
  user.is_admin = false
end

engineering_user = User.find_or_create_by!(email: "leo@meetingrooms.test") do |user|
  user.name = "Leo Engineering"
  user.department = "Engineering"
  user.max_capacity_allowed = 15
  user.is_admin = false
end

puts "Seeding rooms..."
focus_room = Room.find_or_create_by!(name: "Focus-1") do |room|
  room.capacity = 4
  room.has_projector = false
  room.has_video_conference = true
  room.floor = 1
end

meeting_room = Room.find_or_create_by!(name: "Meeting-Blue") do |room|
  room.capacity = 8
  room.has_projector = true
  room.has_video_conference = true
  room.floor = 2
end

board_room = Room.find_or_create_by!(name: "Board-Room") do |room|
  room.capacity = 20
  room.has_projector = true
  room.has_video_conference = true
  room.floor = 3
end

base_day = Time.zone.now.next_occurring(:monday)

slots = {
  planning_start: base_day.change(hour: 10, min: 0),
  planning_end: base_day.change(hour: 11, min: 0),
  retro_start: base_day.change(hour: 11, min: 30),
  retro_end: base_day.change(hour: 12, min: 30),
  training_start: base_day.change(hour: 14, min: 0),
  training_end: base_day.change(hour: 16, min: 0),
  cancelled_start: base_day.change(hour: 16, min: 0),
  cancelled_end: base_day.change(hour: 17, min: 0)
}

puts "Seeding reservations..."
[
  {
    room: meeting_room,
    user: product_user,
    title: "Product Planning",
    starts_at: slots[:planning_start],
    ends_at: slots[:planning_end],
    recurring: "weekly",
    recurring_until: (slots[:planning_start].to_date + 3.weeks),
    cancelled_at: nil
  },
  {
    room: focus_room,
    user: engineering_user,
    title: "Engineering Retro",
    starts_at: slots[:retro_start],
    ends_at: slots[:retro_end],
    recurring: nil,
    recurring_until: nil,
    cancelled_at: nil
  },
  {
    room: board_room,
    user: admin,
    title: "Leadership Training",
    starts_at: slots[:training_start],
    ends_at: slots[:training_end],
    recurring: "daily",
    recurring_until: (slots[:training_start].to_date + 2.days),
    cancelled_at: nil
  },
  {
    room: meeting_room,
    user: product_user,
    title: "Old Cancelled Slot",
    starts_at: slots[:cancelled_start],
    ends_at: slots[:cancelled_end],
    recurring: nil,
    recurring_until: nil,
    cancelled_at: Time.zone.now
  }
].each do |attrs|
  reservation = Reservation.find_or_initialize_by(
    room_id: attrs[:room].id,
    starts_at: attrs[:starts_at],
    title: attrs[:title]
  )
  reservation.assign_attributes(attrs.except(:room, :user).merge(room: attrs[:room], user: attrs[:user]))
  reservation.save!
end

puts "Seed completed."
puts "Users: #{User.count}, Rooms: #{Room.count}, Reservations: #{Reservation.count}"
