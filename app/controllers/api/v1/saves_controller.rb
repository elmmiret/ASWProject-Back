class Api::V1::SavesController < Api::V1::BaseController
    before_action :authenticate_user_with_api_key!

    # POST /api/v1/posts/:post_id/save
    def create
      post = Post.find(params[:post_id])
      save = @current_user.saves.find_or_create_by(post: post)
      render json: { message: "Post saved successfully", saved: true }, status: :ok
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Post not found" }, status: :not_found
    end

    # DELETE /api/v1/posts/:post_id/save
    def destroy
      post = Post.find(params[:post_id])
      save = @current_user.saves.find_by(post: post)
      if save&.destroy
        render json: { message: "Post unsaved successfully", saved: false }, status: :ok
      else
        render json: { error: "Save not found" }, status: :not_found
      end
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Post not found" }, status: :not_found
    end

    # POST /api/v1/comments/:id/save
    def create_comment
      @comment = Comment.find(params[:id])
      save = @current_user.comment_saves.find_or_create_by(comment: @comment, post: @comment.post)
      render json: { message: "Comment saved successfully", saved: true }, status: :ok
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Comment not found" }, status: :not_found
    end

    # DELETE /api/v1/comments/:id/save
    def destroy_comment
      comment = Comment.find(params[:id])
      save = @current_user.comment_saves.find_by(comment: comment)
      if save&.destroy
        render json: { message: "Comment unsaved successfully", saved: false }, status: :ok
      else
        render json: { error: "Save not found" }, status: :not_found
      end
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Comment not found" }, status: :not_found
    end
end
