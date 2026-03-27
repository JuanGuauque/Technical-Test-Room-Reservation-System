class Room < ApplicationRecord
  has_many :reservations, dependent: :restrict_with_error

  validates :name, presence: true
  validates :capacity, presence: true, numericality: { only_integer: true, greater_than: 0 }

  scope :bookable_by, lambda { |user|
    return all if user&.is_admin?
    return none if user.nil?

    where("capacity <= ?", user.max_capacity_allowed)
  }
end
