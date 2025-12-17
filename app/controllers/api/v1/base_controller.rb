module Api
  module V1
    class BaseController < ActionController::API
      # Desactivamos la verificación CSRF para la API (importante)
      skip_before_action :verify_authenticity_token, raise: false

      before_action :set_current_user_if_present

      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActionController::ParameterMissing, with: :bad_request

      private

      def authenticate_user_with_api_key!
        api_key = request.headers["X-Api-Key"]

        # FIX: Si no hay API Key, devolvemos error directamente.
        # Esto evita que User.find_by(api_key: nil) encuentre un usuario sin clave.
        if api_key.blank?
          return render json: { error: "Unauthorized: Missing API Key" }, status: :unauthorized
        end

        @current_user = User.find_by(api_key: api_key)

        unless @current_user
          render json: { error: "Unauthorized: Invalid API Key" }, status: :unauthorized
        end
      end

      def set_current_user_if_present
        api_key = request.headers["X-Api-Key"]
        if api_key.present?
          @current_user = User.find_by(api_key: api_key)
          # --- ADD THIS LOG LINE TO DEBUG ---
          Rails.logger.info "AUTH DEBUG: API Key found! User: #{@current_user&.id || 'None'}"
        else
          Rails.logger.info "AUTH DEBUG: No API Key header detected."
        end
      end

      serialization_scope :current_user

      def current_user
        @current_user
      end

      def not_found
        render json: { error: "Not found" }, status: :not_found
      end

      def bad_request(exception)
        render json: { error: exception.message }, status: :bad_request
      end

      # ... (Tus métodos de ordenación apply_post_sorting y apply_comment_sorting se quedan igual) ...
      def apply_post_sorting(scope, default_sort: "new")
        sort_order = params.fetch(:sort, default_sort)
        case sort_order
        when "new" then scope.order(created_at: :desc)
        when "old" then scope.order(created_at: :asc)
        when "top" then scope.order(score: :desc)
        when "comments" then scope.order(comments_count: :desc)
        else scope.order(created_at: :desc)
        end
      end

      def apply_comment_sorting(scope, default_sort: "new")
        sort_order = params.fetch(:sort, default_sort)
        case sort_order
        when "new" then scope.order(created_at: :desc)
        when "old" then scope.order(created_at: :asc)
        when "top" then scope.order(score: :desc)
        else scope.order(created_at: :desc)
        end
      end
    end
  end
end
