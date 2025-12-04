class Api::V1::UsersController < Api::V1::BaseController
  # GET /api/v1/users/:id
  def show
    @user = User.find_by!(username: params[:username])
    render json: @user, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  # GET /api/v1/users/me
  def me
    render json: @current_user, status: :ok
  end

  # PUT/PATCH /api/v1/users/me
  def update
    if @current_user.update(user_params)
      render json: @current_user, status: :ok
    else
      render json: { errors: @current_user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/users/me
  def destroy
    @current_user.destroy
    render json: { message: "User deleted successfully" }, status: :ok
  end

  private

  def user_params
    if params[:user].present?
      params.require(:user).permit(:username, :full_name, :avatar, :banner, :bio)
    else
      params.permit(:username, :full_name, :avatar, :banner, :bio)
    end
  end
end
