module Api
  module V1
    class BaseController < ApplicationController
      private

      def render_errors(errors, status: :unprocessable_entity)
        render json: { errors: Array(errors) }, status:
      end

      def current_user
        @current_user ||= User.find_by(id: request.headers["X-User-Id"] || params[:current_user_id])
      end

      def require_admin!
        return if current_user&.is_admin?

        render_errors("Admin privileges are required", status: :forbidden)
      end
    end
  end
end
