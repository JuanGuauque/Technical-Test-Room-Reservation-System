module Api
  module V1
    class ReservationsController < BaseController
      def index
        reservations = Reservation.includes(:room, :user).order(:starts_at)
        render json: reservations.as_json(include: { room: { only: %i[id name] }, user: { only: %i[id name email] } })
      end

      def show
        reservation = Reservation.find_by(id: params[:id])
        return render_errors("Reservation not found", status: :not_found) if reservation.nil?

        render json: reservation
      end

      def create
        user = User.find_by(id: reservation_params[:user_id])
        room = Room.find_by(id: reservation_params[:room_id])

        return render_errors("User not found", status: :not_found) if user.nil?
        return render_errors("Room not found", status: :not_found) if room.nil?

        result = Reservations::CreateService.new(
          user:,
          room:,
          params: reservation_params.except(:user_id, :room_id)
        ).call

        if result.success?
          render json: result.reservations, status: :created
        else
          render_errors(result.errors)
        end
      end

      def cancel
        reservation = Reservation.find_by(id: params[:id])
        return render_errors("Reservation not found", status: :not_found) if reservation.nil?

        result = Reservations::CancelService.new(reservation:).call
        if result.success?
          render json: result.reservation
        else
          render_errors(result.errors)
        end
      end

      private

      def reservation_params
        params.require(:reservation).permit(
          :user_id,
          :room_id,
          :title,
          :starts_at,
          :ends_at,
          :recurring,
          :recurring_until
        )
      end
    end
  end
end
