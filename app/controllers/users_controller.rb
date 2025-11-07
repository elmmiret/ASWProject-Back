class UsersController < ApplicationController
  before_action :authenticate_user!
  def profile
    @user = current_user
    @user.update(views: @user.views + 1)
  end
end
