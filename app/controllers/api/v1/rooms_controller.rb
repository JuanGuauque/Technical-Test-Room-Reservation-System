module Api
  module V1
    class RoomsController < BaseController
      def index
        render json: Room.order(:id)
      end

      def show
        room = Room.find_by(id: params[:id])
        return render_errors("Room not found", status: :not_found) if room.nil?

        render json: room
      end

      def create
        return if require_admin_performed?

        room = Room.new(room_params)
        if room.save
          render json: room, status: :created
        else
          render_errors(room.errors.full_messages)
        end
      end

      def availability
        room = Room.find_by(id: params[:id])
        return render_errors("Room not found", status: :not_found) if room.nil?

        date = Date.parse(params[:date])
        range_start = date.beginning_of_day
        range_end = date.end_of_day

        reservations = room.reservations.active
                           .overlapping(range_start, range_end)
                           .order(:starts_at)
                           .select(:id, :title, :starts_at, :ends_at)

        render json: {
          room_id: room.id,
          date: date,
          reservations:
        }
      rescue ArgumentError
        render_errors("Invalid date format. Use YYYY-MM-DD")
      end

      private

      def require_admin_performed?
        require_admin!
        performed?
      end

      def room_params
        params.require(:room).permit(:name, :capacity, :has_projector, :has_video_conference, :floor)
      end
    end
  end
end
