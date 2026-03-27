require 'rails_helper'

RSpec.describe Reservation, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:room) }
    it { is_expected.to belong_to(:user) }
  end

  describe "validations" do
    let(:reservation) { build(:reservation) }

    it "is valid with default factory values" do
      expect(reservation).to be_valid
    end

    it "requires ends_at to be after starts_at" do
      reservation.ends_at = reservation.starts_at

      expect(reservation).not_to be_valid
      expect(reservation.errors[:ends_at]).to include("must be after starts_at")
    end

    it "rejects reservations longer than 4 hours" do
      reservation.ends_at = reservation.starts_at + 5.hours

      expect(reservation).not_to be_valid
      expect(reservation.errors.full_messages).to include("Reservation cannot last more than 4 hours")
    end

    it "rejects weekend reservations" do
      saturday_start = Time.zone.now.next_occurring(:saturday).change(hour: 10, min: 0)
      reservation.starts_at = saturday_start
      reservation.ends_at = saturday_start + 1.hour

      expect(reservation).not_to be_valid
      expect(reservation.errors.full_messages).to include("Reservation must be Monday through Friday")
    end

    it "requires recurring_until when recurring is present" do
      reservation.recurring = "weekly"
      reservation.recurring_until = nil

      expect(reservation).not_to be_valid
      expect(reservation.errors[:recurring_until]).to include("must be present for recurring reservations")
    end
  end

  describe "scopes" do
    let(:base_start) { Time.zone.now.next_occurring(:monday).change(hour: 10, min: 0) }
    let!(:active_future) do
      create(:reservation, starts_at: base_start, ends_at: base_start + 1.hour, cancelled_at: nil)
    end
    let!(:cancelled_future) do
      create(
        :reservation,
        starts_at: base_start + 1.day,
        ends_at: base_start + 1.day + 1.hour,
        cancelled_at: Time.zone.now
      )
    end

    it "filters active and cancelled reservations" do
      expect(Reservation.active).to include(active_future)
      expect(Reservation.active).not_to include(cancelled_future)
      expect(Reservation.cancelled).to include(cancelled_future)
    end

    it "returns future reservations" do
      expect(Reservation.future).to include(active_future, cancelled_future)
    end

    it "finds overlapping reservations" do
      overlapping = Reservation.overlapping(active_future.starts_at + 15.minutes, active_future.ends_at - 15.minutes)
      expect(overlapping).to include(active_future)
      expect(overlapping).not_to include(cancelled_future)
    end
  end
end
