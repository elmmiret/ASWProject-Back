# app/controllers/posts_controller.rb
class PostsController < ApplicationController
  before_action :set_post, only: [ :show, :destroy ]
  before_action :authenticate_user!, except: %i[show comments_index]

  def new
    @post = current_user.posts.new
  end

  def show
    # @post is set by set_post. This will render
    # app/views/home/show.html.erb (which you may need to create)
    # or redirect to the post's comments page if that is your design.
    # For now, let's redirect to the comments page, which is your
    # current way of viewing a single post's details.
    redirect_to post_comments_path(@post)
  end

  def create
    @post = current_user.posts.new(post_params)

    # Setting temporary mock values
    @post.score = 0
    @post.comments_count = 0
    @post.author = current_user.username

    if @post.save
      redirect_to root_path, notice: "Post '#{@post.title}' successfully created!"
    else
      render "posts/new", status: :unprocessable_entity
    end
  end

  # NEW ACTION: Handles the comments list view
  def comments_index
    # Finds the post using the :post_id from the URL (provided by the nested route)
    @post = Post.find(params[:post_id])

    # Fetch all comments for that post
    @comments = @post.comments.all.order(created_at: :desc)

    # Renders the app/views/posts/comments_index.html.erb view
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Post not found."
  end

  def destroy
    return_path = params[:return_to].presence || root_path
    @post.destroy
    redirect_to return_path, notice: "Post was successfully deleted."
  end

  private
  def set_post
    @post = Post.find(params[:id])
  end

  def post_params
    params.require(:post).permit(:title, :community_id, :content, :url, :image)
  end
end
