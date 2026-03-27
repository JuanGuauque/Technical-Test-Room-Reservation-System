class Reservation < ApplicationRecord
  RECURRING_TYPES = %w[daily weekly].freeze
  MAX_DURATION = 4.hours

  belongs_to :room
  belongs_to :user

  validates :title, :starts_at, :ends_at, presence: true
  validates :recurring, inclusion: { in: RECURRING_TYPES }, allow_nil: true
  validate :ends_after_start
  validate :duration_within_limit
  validate :within_business_hours
  validate :recurring_fields_consistency

  scope :active, -> { where(cancelled_at: nil) }
  scope :cancelled, -> { where.not(cancelled_at: nil) }
  scope :future, -> { where("starts_at > ?", Time.current) }
  scope :for_room, ->(room_id) { where(room_id:) }
  scope :for_user, ->(user_id) { where(user_id:) }
  scope :overlapping, lambda { |start_time, end_time|
    where("starts_at < ? AND ends_at > ?", end_time, start_time)
  }

  private

  def ends_after_start
    return unless time_window_present?
    return if ends_at > starts_at

    errors.add(:ends_at, "must be after starts_at")
  end

  def duration_within_limit
    return unless time_window_present?
    return if (ends_at - starts_at) <= MAX_DURATION

    errors.add(:base, "Reservation cannot last more than 4 hours")
  end

  def within_business_hours
    return unless time_window_present?

    local_start = starts_at.in_time_zone
    local_end = ends_at.in_time_zone

    unless weekday?(local_start) && weekday?(local_end)
      errors.add(:base, "Reservation must be Monday through Friday")
      return
    end

    return if business_time?(local_start) && business_time?(local_end)

    errors.add(:base, "Reservation must be between 09:00 and 18:00")
  end

  def recurring_fields_consistency
    if recurring.present?
      errors.add(:recurring_until, "must be present for recurring reservations") if recurring_until.blank?
      return
    end

    return if recurring_until.blank?

    errors.add(:recurring_until, "must be blank when reservation is not recurring")
  end

  def weekday?(time)
    (1..5).cover?(time.wday)
  end

  def business_time?(time)
    minutes = (time.hour * 60) + time.min
    minutes >= 9 * 60 && minutes <= 18 * 60
  end

  def time_window_present?
    starts_at.present? && ends_at.present?
  end
end
