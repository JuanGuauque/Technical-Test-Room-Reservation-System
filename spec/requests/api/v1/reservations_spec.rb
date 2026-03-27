require "rails_helper"

RSpec.describe "Api::V1::Reservations", type: :request do
  let(:room) { create(:room, capacity: 10) }
  let(:user) { create(:user, max_capacity_allowed: 10) }
  let(:starts_at) { Time.zone.now.next_occurring(:monday).change(hour: 10, min: 0) }
  let(:ends_at) { starts_at + 1.hour }

  describe "POST /api/v1/reservations" do
    it "creates a reservation" do
      post "/api/v1/reservations", params: {
        reservation: {
          user_id: user.id,
          room_id: room.id,
          title: "Kickoff",
          starts_at: starts_at,
          ends_at: ends_at
        }
      }

      expect(response).to have_http_status(:created)
      expect(Reservation.count).to eq(1)
    end

    it "returns validation errors when overlap exists" do
      create(:reservation, room: room, starts_at: starts_at + 15.minutes, ends_at: ends_at + 15.minutes)

      post "/api/v1/reservations", params: {
        reservation: {
          user_id: user.id,
          room_id: room.id,
          title: "Overlap",
          starts_at: starts_at,
          ends_at: ends_at
        }
      }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["errors"]).not_to be_empty
    end
  end

  describe "PATCH /api/v1/reservations/:id/cancel" do
    it "cancels eligible reservations" do
      reservation = create(:reservation)

      patch "/api/v1/reservations/#{reservation.id}/cancel"

      expect(response).to have_http_status(:ok)
      expect(reservation.reload.cancelled_at).not_to be_nil
    end
  end
end
