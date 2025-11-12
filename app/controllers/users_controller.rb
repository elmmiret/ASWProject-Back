class UsersController < ApplicationController
  before_action :authenticate_user!

  rescue_from ActiveRecord::RecordNotFound, with: :user_not_found
  def profile
    @user = User.find(params[:id])
    if @user != current_user
      User.increment_counter(:views, @user.id)
    end
  end

  private

  def user_not_found
    redirect_to root_path, alert: "Usuario no encontrado."
  end
end
