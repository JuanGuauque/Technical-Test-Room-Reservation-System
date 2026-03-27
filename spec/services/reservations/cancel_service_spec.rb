require "rails_helper"

RSpec.describe Reservations::CancelService, type: :service do
  it "cancels reservation when more than 60 minutes remain" do
    reservation = create(
      :reservation,
      starts_at: Time.zone.now.next_occurring(:monday).change(hour: 10, min: 0),
      ends_at: Time.zone.now.next_occurring(:monday).change(hour: 11, min: 0)
    )

    result = described_class.new(reservation: reservation).call

    expect(result.success?).to be(true)
    expect(result.reservation.cancelled_at).not_to be_nil
  end

  it "rejects cancellation when less than 60 minutes remain" do
    reservation = create(:reservation)
    reservation.update_columns(starts_at: Time.zone.now + 45.minutes, ends_at: Time.zone.now + 90.minutes)

    result = described_class.new(reservation: reservation).call

    expect(result.success?).to be(false)
    expect(result.errors).to include("Reservation can only be cancelled more than 60 minutes before starts_at")
  end

  it "rejects already cancelled reservations" do
    reservation = create(:reservation, cancelled_at: Time.zone.now)

    result = described_class.new(reservation: reservation).call

    expect(result.success?).to be(false)
    expect(result.errors).to include("Reservation is already cancelled")
  end
end
