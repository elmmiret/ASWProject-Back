class Api::V1::Users::PostsController < Api::V1::BaseController
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  # GET /api/v1/users/:id/posts
  def index
    @user = User.find_by!(id: params[:user_id])
    @posts = @user.posts.includes(:user, :community)
    @posts = apply_post_sorting(@posts)
    render json: @posts, each_serializer: PostSummarySerializer, status: :ok
  end

  def not_found(exception)
    resource_name = exception.model.underscore.humanize rescue "Resource"

    render json: { error: "#{resource_name} not found" }, status: :not_found
  end
end
