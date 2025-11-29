class Api::V1::CommentsController < Api::V1::BaseController
    before_action :authenticate_user_with_api_key!, only: [ :create, :update, :destroy, :upvote, :downvote ]
    before_action :set_comment, only: [ :update, :destroy, :upvote, :downvote ]
    before_action :authorize_user!, only: [ :update, :destroy ]

    def index
      @post = Post.find_by(id: params[:post_id])

      if @post
        @comments = @post.comments
          .top_level
          .includes(:user, replies: :user)

        render json: @comments, each_serializer: CommentSerializer, include: "**", status: :ok
      else
        render json: { error: "Post not found" }, status: :not_found
      end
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

    # PUT/PATCH /api/v1/posts/:post_id/comments/:id
    def update
      if @comment.update(comment_content_param)
        render json: @comment
      else
        render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
      end
    end

    # DELETE /api/v1/posts/:post_id/comments/:id
    def destroy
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
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Comment not found" }, status: :not_found
    end

    def authorize_user!
      unless @comment.user == @current_user
        render json: { error: "Forbidden" }, status: :forbidden
      end
    end

    def comment_params
      params.require(:comment).permit(:content, :parent_id)
    end

    def comment_content_param
      params.require(:comment).permit(:content)
    end
end
