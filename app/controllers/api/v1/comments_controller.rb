class Api::V1::CommentsController < Api::V1::BaseController
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActionController::ParameterMissing, with: :validation_error
  before_action :authenticate_user_with_api_key!, only: [ :create, :update, :destroy, :upvote, :downvote ]
  before_action :set_comment, only: [ :update, :destroy, :upvote, :downvote ]
  before_action :authorize_user!, only: [ :update, :destroy ]

  def index
    @post = Post.find(params[:post_id])

    @comments = @post.comments
        .top_level
        .includes(:user, replies: :user)

    render json: @comments, each_serializer: CommentSerializer, include: "**", status: :ok
  end

  # POST /api/v1/posts/:post_id/comments
  def create
    post = Post.find(params[:post_id])
    comment = post.comments.new(comment_params)
    comment.user = @current_user

    if comment.save
      render json: comment, status: :created
    else
      render json: { errors: comment.errors.full_messages }, status: :unprocessable_content
    end
  end

  # PUT/PATCH /api/v1/posts/:post_id/comments/:id
  def update
    _ = Post.find(params[:post_id])
    if @comment.update(comment_content_param)
      render json: @comment, status: :ok
    else
      render json: { errors: @comment.errors.full_messages }, status: :unprocessable_content
    end
  end

  # DELETE /api/v1/posts/:post_id/comments/:id
  def destroy
    _ = Post.find(params[:post_id])
    @comment.destroy
    head :no_content
  end

  def upvote
    @comment.upvote_by @current_user
    render json: { message: "Upvoted" }
  end

  def downvote
    @comment.downvote_by @current_user
    render json: { message: "Downvoted" }
  end

  private

  def set_comment
    @comment = Comment.find(params[:id])
  end

  def authorize_user!
    unless @comment.user == @current_user
      render json: { error: "Forbidden" }, status: :forbidden
    end
  end

  def not_found(exception)
    resource_name = exception.model.underscore.humanize rescue "Resource"

    render json: { error: "#{resource_name} not found" }, status: :not_found
  end

  def validation_error(exception)
    render json: { errors: [ exception.message ] }, status: :unprocessable_content
  end

  def comment_params
    params.require(:comment).permit(:content, :parent_id)
  end

  def comment_content_param
    params.require(:comment).permit(:content)
  end
end
