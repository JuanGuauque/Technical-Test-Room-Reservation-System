class User < ApplicationRecord
  has_many :reservations, dependent: :restrict_with_error

  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :max_capacity_allowed, presence: true,
                                   numericality: { only_integer: true, greater_than: 0 }
  validates :is_admin, inclusion: { in: [true, false] }

  scope :admins, -> { where(is_admin: true) }
  scope :regular_users, -> { where(is_admin: false) }
end
