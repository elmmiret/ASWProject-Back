class UsersController < ApplicationController
  before_action :authenticate_user!

  rescue_from ActiveRecord::RecordNotFound, with: :user_not_found
  def profile
    @user = User.find(params[:id])
    if @user != current_user
      User.increment_counter(:views, @user.id)
    end

    @posts = apply_post_sorting(@user.posts)
    @comments = apply_comment_sorting(@user.comments)

    @saved_posts = @user.saved_posts
                        .includes(:community, :user, :votes, image_attachment: :blob)
                        .order("saves.created_at DESC")

    @saved_comments = @user.comment_saves
                        .includes(:comment)
                        .order(created_at: :desc)
  end

  private

  def user_not_found
    redirect_to root_path, alert: "Usuario no encontrado."
  end
end
