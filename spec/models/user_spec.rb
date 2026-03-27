require 'rails_helper'

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:reservations).dependent(:restrict_with_error) }
  end

  describe "validations" do
    subject(:user) { build(:user) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_presence_of(:max_capacity_allowed) }
    it { is_expected.to validate_inclusion_of(:is_admin).in_array([true, false]) }
    it { is_expected.to validate_numericality_of(:max_capacity_allowed).is_greater_than(0) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
  end

  describe "scopes" do
    it "returns admins and regular users separately" do
      admin = create(:user, :admin)
      regular = create(:user)

      expect(User.admins).to include(admin)
      expect(User.admins).not_to include(regular)
      expect(User.regular_users).to include(regular)
      expect(User.regular_users).not_to include(admin)
    end
  end
end
