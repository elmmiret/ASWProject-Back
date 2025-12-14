class Api::V1::CommentsController < Api::V1::BaseController
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActionController::ParameterMissing, with: :validation_error
  before_action :authenticate_user_with_api_key!, only: [ :create, :update, :destroy, :upvote, :downvote, :subscribed ]
  before_action :set_comment, only: [ :show, :update, :destroy, :upvote, :downvote ]
  before_action :authorize_user!, only: [ :update, :destroy ]

  # GET /api/v1/posts/:post_id/comments
  # GET /api/v1/comments
  def index
    if params[:post_id].present?
      @post = Post.find(params[:post_id])
      @comments = @post.comments.top_level.includes(:user, post: [ :community ])
    else
      @comments = Comment.top_level.includes(:user, post: [ :community ])
    end
    @comments = apply_comment_sorting(@comments)

    render json: @comments, include: "**", status: :ok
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

  # GET /api/v1/comments/:id
  def show
    render json: @comment, status: :ok
  end

  # PUT/PATCH /api/v1/comments/:id
  def update
    if @comment.update(comment_content_param)
      render json: @comment, status: :ok
    else
      render json: { errors: @comment.errors.full_messages }, status: :unprocessable_content
    end
  end

  # DELETE /api/v1/comments/:id
  def destroy
    @comment.destroy
    head :no_content
  end

  # POST /api/v1/comments/:id/upvote
  def upvote
    result = Vote.handle_vote_for(votable: @comment, user: @current_user, new_value: 1)
    render json: { comment_id: @comment.id, score: @comment.score }.merge(result), status: :ok
  end

  # POST /api/v1/comments/:id/downvote
  def downvote
    result = Vote.handle_vote_for(votable: @comment, user: current_user, new_value: -1)
    render json: { comment_id: @comment.id, score: @comment.score }.merge(result), status: :ok
  end

  # GET /api/v1/comments/subscribed
  def subscribed
    subscribed_community_ids = @current_user.subscribed_communities.pluck(:id)

    subscribed_post_ids = Post.where(community_id: subscribed_community_ids).pluck(:id)

    @comments = Comment
                  .where(post_id: subscribed_post_ids)
                  .includes(:user, post: [ :community ])

    @comments = apply_comment_sorting(@comments)

    render json: @comments, each_serializer: CommentSummarySerializer, status: :ok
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
