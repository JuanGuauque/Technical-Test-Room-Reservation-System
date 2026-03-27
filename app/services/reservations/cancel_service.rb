module Reservations
  class CancelService
    Result = Struct.new(:success?, :reservation, :errors, keyword_init: true)

    def initialize(reservation:)
      @reservation = reservation
      @errors = []
    end

    def call
      validate_cancellation_window
      validate_not_cancelled
      return failure_result if @errors.any?

      Reservation.transaction do
        reservation.update!(cancelled_at: Time.current)
      end

      Result.new(success?: true, reservation:, errors: [])
    rescue ActiveRecord::RecordInvalid => e
      @errors << e.record.errors.full_messages.to_sentence
      failure_result
    end

    private

    attr_reader :reservation

    def validate_cancellation_window
      return if reservation.starts_at > 60.minutes.from_now

      @errors << "Reservation can only be cancelled more than 60 minutes before starts_at"
    end

    def validate_not_cancelled
      return if reservation.cancelled_at.nil?

      @errors << "Reservation is already cancelled"
    end

    def failure_result
      Result.new(success?: false, reservation:, errors: @errors.uniq)
    end
  end
end
