class Api::V1::Users::CommentsController < Api::V1::BaseController
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  # GET /api/v1/users/:id/comments
  def index
    @user = User.find_by!(id: params[:user_id])
    @comments = @user.comments.includes(:user, post: [ :community ])
    @comments = apply_comment_sorting(@comments)
    render json: @comments, each_serializer: CommentSummarySerializer, status: :ok
  end

  def not_found(exception)
    resource_name = exception.model.underscore.humanize rescue "Resource"

    render json: { error: "#{resource_name} not found" }, status: :not_found
  end
end
