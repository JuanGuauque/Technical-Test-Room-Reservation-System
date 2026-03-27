module Reservations
  class CreateService
    Result = Struct.new(:success?, :reservations, :errors, keyword_init: true)

    def initialize(user:, room:, params:)
      @user = user
      @room = room
      @params = params
      @errors = []
    end

    def call
      occurrences = build_occurrences
      return failure_result if @errors.any?

      validate_business_rules(occurrences)
      return failure_result if @errors.any?

      records = []

      Reservation.transaction do
        occurrences.each do |occurrence|
          reservation = Reservation.create!(occurrence)
          records << reservation
        end
      end

      Result.new(success?: true, reservations: records, errors: [])
    rescue ActiveRecord::RecordInvalid => e
      @errors << e.record.errors.full_messages.to_sentence
      failure_result
    end

    private

    attr_reader :user, :room, :params

    def build_occurrences
      recurring = params[:recurring].presence
      return [base_attributes] if recurring.blank?

      recurring_until = params[:recurring_until]
      if recurring_until.blank?
        @errors << "recurring_until must be present for recurring reservations"
        return []
      end

      current_start = cast_time(params[:starts_at])
      current_end = cast_time(params[:ends_at])
      if current_start.nil? || current_end.nil?
        @errors << "starts_at and ends_at must be valid datetimes"
        return []
      end
      last_date = recurring_until.to_date
      interval = recurring == "daily" ? 1.day : 1.week
      occurrences = []

      while current_start.to_date <= last_date
        occurrences << base_attributes.merge(starts_at: current_start, ends_at: current_end)
        current_start += interval
        current_end += interval
      end

      occurrences
    end

    def validate_business_rules(occurrences)
      validate_capacity_rule
      validate_active_limit_rule(occurrences.size)
      validate_no_overlap_rule(occurrences)
      validate_model_constraints(occurrences)
    end

    def validate_capacity_rule
      return if user.is_admin?
      return if room.capacity <= user.max_capacity_allowed

      @errors << "Room capacity exceeds user's max_capacity_allowed"
    end

    def validate_active_limit_rule(new_records_count)
      return if user.is_admin?

      existing_active_future = user.reservations.active.future.count
      if (existing_active_future + new_records_count) > 3
        @errors << "User cannot have more than 3 active future reservations"
      end
    end

    def validate_no_overlap_rule(occurrences)
      occurrences.each do |occurrence|
        overlapping = Reservation.active
                                 .for_room(room.id)
                                 .overlapping(occurrence[:starts_at], occurrence[:ends_at])
                                 .exists?
        if overlapping
          @errors << "Room already has an active reservation that overlaps with selected time"
          break
        end
      end
    end

    def validate_model_constraints(occurrences)
      occurrences.each do |occurrence|
        reservation = Reservation.new(occurrence)
        next if reservation.valid?

        @errors << reservation.errors.full_messages.to_sentence
      end
    end

    def base_attributes
      {
        user:,
        room:,
        title: params[:title],
        starts_at: cast_time(params[:starts_at]),
        ends_at: cast_time(params[:ends_at]),
        recurring: params[:recurring],
        recurring_until: params[:recurring_until]
      }
    end

    def cast_time(value)
      return value if value.is_a?(Time) || value.is_a?(ActiveSupport::TimeWithZone)
      return nil if value.blank?

      Time.zone.parse(value.to_s)
    end

    def failure_result
      Result.new(success?: false, reservations: [], errors: @errors.uniq)
    end
  end
end
