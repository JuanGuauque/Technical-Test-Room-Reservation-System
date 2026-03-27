module Api
  module V1
    class UsersController < BaseController
      def index
        render json: User.order(:id)
      end

      def show
        user = User.find_by(id: params[:id])
        return render_errors("User not found", status: :not_found) if user.nil?

        render json: user
      end

      def create
        user = User.new(user_params)
        if user.save
          render json: user, status: :created
        else
          render_errors(user.errors.full_messages)
        end
      end

      private

      def user_params
        params.require(:user).permit(:name, :email, :department, :max_capacity_allowed, :is_admin)
      end
    end
  end
end
