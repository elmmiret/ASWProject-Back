class Api::V1::Users::CommentsController < Api::V1::BaseController
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  def index
    @user = User.find_by!(username: params[:user_username])
    @comments = @user.comments.top_level.includes(:user, post: [ :community ])
    @comments = apply_comment_sorting(@comments)
    render json: @comments, include: "**", status: :ok
  end

  def not_found(exception)
    resource_name = exception.model.underscore.humanize rescue "Resource"

    render json: { error: "#{resource_name} not found" }, status: :not_found
  end
end
