class Api::V1::BaseController < ActionController::API
    def authenticate_wih_api
      api_key = request.headers["X-Api-Key"]
      unless api_key.present?
        render json: { error: "Missing api-key" }, status: :unauthorized
        return
      end

      @user = User.find_by_api_key(api_key)

      unless @user
        render json: { error: "Invalid api-key" }, status: :not_found
        return
      end

      @current_api_user = @user
    end
end
