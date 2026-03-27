require 'rails_helper'

RSpec.describe Room, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:reservations).dependent(:restrict_with_error) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:capacity) }
    it { is_expected.to validate_numericality_of(:capacity).is_greater_than(0) }
  end

  describe ".bookable_by" do
    let!(:small_room) { create(:room, capacity: 4) }
    let!(:large_room) { create(:room, capacity: 20) }

    it "returns every room for admins" do
      admin = create(:user, :admin)

      expect(Room.bookable_by(admin)).to match_array([small_room, large_room])
    end

    it "returns only rooms within max capacity for regular users" do
      user = create(:user, max_capacity_allowed: 10)

      expect(Room.bookable_by(user)).to include(small_room)
      expect(Room.bookable_by(user)).not_to include(large_room)
    end
  end
end
