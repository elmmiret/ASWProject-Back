# app/controllers/home_controller.rb

class CommentsController < ApplicationController
  before_action :set_post
  before_action :set_comments, only: [ :index ]
  before_action :set_comment, only: [ :destroy ]

  def index
  end

  def new
    # @post is already set. We initialize a new comment belonging to this post.
    @comment = @post.comments.new
  end

  def create
    @comment = @post.comments.new(comment_params)

    if @comment.save
      # Redirect back to the list of comments for this post
      redirect_to post_comments_path(@post), notice: "Comment was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @comment.destroy!
    redirect_to post_comments_path(@post), notice: "Comment was successfully deleted."
  end

  private

  # Find the Post associated with the current URL parameter
  def set_post
    # Finds the post using the :post_id from the nested route params
    @post = Post.find(params[:post_id])
  rescue ActiveRecord::RecordNotFound
    # Handle case where post is not found
    redirect_to root_path, alert: "Post not found."
  end

  def set_comment
    # Finds the comment using the :id parameter, scoped to the current @post
    @comment = @post.comments.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to post_comments_path(@post), alert: "Comment not found."
  end

  def set_comments
    # Fetch all comments for the current post, ordered newest first
    @comments = @post.comments.all.order(created_at: :desc)
  end

  def comment_params
    # Ensure you permit the content and user_id fields
    params.require(:comment).permit(:content, :user_id)
  end
end
