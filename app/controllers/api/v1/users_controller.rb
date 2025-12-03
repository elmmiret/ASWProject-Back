class Api::V1::UsersController < Api::V1::BaseController
    def show
      begin
        @user = User.find(params[:id])
        render json: @user, status: :ok
      rescue ActiveRecord::RecordNotFound
        render json: { error: "User not found" }, status: :not_found
      end
    end

    def me
      render json: @current_user, status: :ok
    end

    def update
      if @current_user.update(user_params)
        render json: @current_user, status: :ok
      else
        render json: { errors: @current_user.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @current_user.destroy
      render json: { message: "User deleted successfully" }, status: :ok
    end

    private

    def user_params
      params.require(:user).permit(:username, :full_name, :avatar, :banner)
    end
end
