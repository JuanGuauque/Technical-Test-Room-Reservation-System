require "rails_helper"

RSpec.describe Reservations::CreateService, type: :service do
  let(:room) { create(:room, capacity: 10) }
  let(:user) { create(:user, max_capacity_allowed: 10) }
  let(:starts_at) { Time.zone.now.next_occurring(:monday).change(hour: 10, min: 0) }
  let(:ends_at) { starts_at + 1.hour }

  def service_call(extra_params = {})
    described_class.new(
      user: user,
      room: room,
      params: {
        title: "Planning",
        starts_at: starts_at,
        ends_at: ends_at,
        recurring: nil,
        recurring_until: nil
      }.merge(extra_params)
    ).call
  end

  it "creates a valid reservation" do
    result = service_call

    expect(result.success?).to be(true)
    expect(result.reservations.size).to eq(1)
    expect(result.errors).to be_empty
  end

  it "blocks overlaps in same room" do
    create(:reservation, room: room, starts_at: starts_at + 15.minutes, ends_at: ends_at + 15.minutes)

    result = service_call

    expect(result.success?).to be(false)
    expect(result.errors).to include("Room already has an active reservation that overlaps with selected time")
  end

  it "enforces room capacity for regular users" do
    room.update!(capacity: 20)

    result = service_call

    expect(result.success?).to be(false)
    expect(result.errors).to include("Room capacity exceeds user's max_capacity_allowed")
  end

  it "allows admins to bypass capacity and active limit" do
    admin = create(:user, :admin, max_capacity_allowed: 1)
    room.update!(capacity: 50)
    create_list(:reservation, 3, user: admin, starts_at: starts_at + 1.day, ends_at: ends_at + 1.day)

    result = described_class.new(
      user: admin,
      room: room,
      params: { title: "Admin", starts_at: starts_at, ends_at: ends_at }
    ).call

    expect(result.success?).to be(true)
  end

  it "enforces max 3 active future reservations for regular users" do
    create_list(:reservation, 3, user: user, starts_at: starts_at + 1.day, ends_at: ends_at + 1.day)

    result = service_call

    expect(result.success?).to be(false)
    expect(result.errors).to include("User cannot have more than 3 active future reservations")
  end

  it "creates recurring reservations atomically" do
    result = service_call(recurring: "weekly", recurring_until: (starts_at.to_date + 2.weeks))

    expect(result.success?).to be(true)
    expect(result.reservations.size).to eq(3)
  end

  it "rolls back recurring creation if one occurrence is invalid" do
    create(:reservation, room: room, starts_at: starts_at + 1.week, ends_at: ends_at + 1.week)

    result = service_call(recurring: "weekly", recurring_until: (starts_at.to_date + 2.weeks))

    expect(result.success?).to be(false)
    expect(result.reservations).to be_empty
    expect(Reservation.where(title: "Planning", user: user).count).to eq(0)
  end
end
