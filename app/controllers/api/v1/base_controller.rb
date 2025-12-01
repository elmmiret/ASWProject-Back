module Api
  module V1
    class BaseController < ActionController::API
      before_action :authenticate_user_with_api_key!

      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActionController::ParameterMissing, with: :bad_request

      private

      def authenticate_user_with_api_key!
        api_key = request.headers["x-api-key"]
        @current_user = User.find_by(api_key: api_key)

        unless @current_user
          render json: { error: "Unauthorized" }, status: :unauthorized
        end
      end

      def current_user
        @current_user
      end

      def not_found
        render json: { error: "Not found" }, status: :not_found
      end

      def bad_request(exception)
        render json: { error: exception.message }, status: :bad_request
      end

      def apply_post_sorting(scope, default_sort: "new")
        sort_order = params.fetch(:sort, default_sort)

        case sort_order
        when "new"
          scope.order(created_at: :desc)
        when "old"
          scope.order(created_at: :asc)
        when "top"
          scope.order(score: :desc)
        when "comments"
          scope.order(comments_count: :desc)
        else
          scope.order(created_at: :desc)
        end
      end

      def apply_comment_sorting(scope, default_sort: "new")
        sort_order = params.fetch(:sort, default_sort)

        case sort_order
        when "new"
          scope.order(created_at: :desc)
        when "old"
          scope.order(created_at: :asc)
        when "top"
          scope.order(score: :desc)
        else
          scope.order(created_at: :desc)
        end
      end
    end
  end
end
