require "rails_helper"

RSpec.describe "Api::V1::Users", type: :request do
  describe "GET /api/v1/users" do
    it "returns users" do
      create_list(:user, 2)

      get "/api/v1/users"

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(2)
    end
  end

  describe "POST /api/v1/users" do
    it "creates a user" do
      post "/api/v1/users", params: {
        user: {
          name: "Jane",
          email: "jane@example.com",
          department: "Product",
          max_capacity_allowed: 10,
          is_admin: false
        }
      }

      expect(response).to have_http_status(:created)
      expect(User.find_by(email: "jane@example.com")).not_to be_nil
    end
  end
end
