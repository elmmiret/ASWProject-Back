class Api::V1::CommentsController < Api::V1::BaseController
    before_action :authenticate_with_api_key, only: [:create]
  
    # GET /api/v1/posts/:post_id/comments
    def index
      post = Post.find(params[:post_id])
      comments = post.comments.where(parent_id: nil).order(created_at: :desc)
      render json: comments
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Post not found" }, status: :not_found
    end
  
    # POST /api/v1/posts/:post_id/comments
    def create
      post = Post.find(params[:post_id])
      comment = post.comments.new(comment_params)
      comment.user = @current_user
  
      if comment.save
        render json: comment, status: :created
      else
        render json: { errors: comment.errors.full_messages }, status: :unprocessable_entity
      end
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Post not found" }, status: :not_found
    end
  
    private
  
    def comment_params
      params.require(:comment).permit(:content, :parent_id)
    end
  end