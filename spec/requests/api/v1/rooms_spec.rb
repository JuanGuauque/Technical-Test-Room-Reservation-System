require "rails_helper"

RSpec.describe "Api::V1::Rooms", type: :request do
  describe "POST /api/v1/rooms" do
    it "forbids non-admin users" do
      user = create(:user, is_admin: false)

      post "/api/v1/rooms",
           params: { room: { name: "A", capacity: 10 } },
           headers: { "X-User-Id" => user.id.to_s }

      expect(response).to have_http_status(:forbidden)
    end

    it "allows admins" do
      admin = create(:user, :admin)

      post "/api/v1/rooms",
           params: { room: { name: "A", capacity: 10 } },
           headers: { "X-User-Id" => admin.id.to_s }

      expect(response).to have_http_status(:created)
    end
  end

  describe "GET /api/v1/rooms/:id/availability" do
    it "returns active reservations for a specific date" do
      room = create(:room)
      reservation = create(:reservation, room: room)

      get "/api/v1/rooms/#{room.id}/availability", params: { date: reservation.starts_at.to_date.to_s }

      expect(response).to have_http_status(:ok)
      payload = JSON.parse(response.body)
      expect(payload["room_id"]).to eq(room.id)
      expect(payload["reservations"].size).to eq(1)
    end
  end
end
