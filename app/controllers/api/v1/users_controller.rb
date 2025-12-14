class Api::V1::UsersController < Api::V1::BaseController
  before_action :authenticate_user_with_api_key!, only: [ :me, :me_posts, :me_comments,
                :me_saved_posts, :me_saved_comments, :update, :destroy ]

  # GET /api/v1/users/:id
  def show
    @user = User.find_by!(id: params[:id])
    render json: @user, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  # GET /api/v1/users/me
  def me
    render json: @current_user, status: :ok
  end

  # GET /api/v1/users/me/posts
  def me_posts
    @posts = @current_user.posts.includes(:user, :community)
    @posts = apply_post_sorting(@posts)
    render json: @posts, each_serializer: PostSummarySerializer, status: :ok
  end

  # GET /api/v1/users/me/comments
  def me_comments
    @comments = @current_user.comments.top_level.includes(:user, post: [ :community ])
    @comments = apply_comment_sorting(@comments)
    render json: @comments, include: "**", status: :ok
  end

  # GET /api/v1/users/me/saved_posts
  def me_saved_posts
    @posts = @current_user.saved_posts.includes(:user, :community)
    @posts = apply_post_sorting(@posts)
    render json: @posts, each_serializer: PostSummarySerializer, status: :ok
  end

  # GET /api/v1/users/me/saved_comments
  def me_saved_comments
    @comments = @current_user.saved_comments.includes(:user, post: [ :community ])
    @comments = apply_comment_sorting(@comments)
    render json: @comments, each_serializer: CommentSummarySerializer, status: :ok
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
