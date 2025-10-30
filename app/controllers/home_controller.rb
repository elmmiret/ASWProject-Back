# app/controllers/home_controller.rb

class HomeController < ApplicationController
  # Runs before the index action to ensure all posts are fetched.
  before_action :set_posts, only: [ :index ]
  before_action :set_post, only: [ :show, :destroy ]

  # Renders the main feed: app/views/home/index.html.erb
  def index
    # @posts is now set by set_posts, which fetches from the database.
  end

  def show
    # @post is set by set_post. This will render
    # app/views/home/show.html.erb (which you may need to create)
    # or redirect to the post's comments page if that is your design.
    # For now, let's redirect to the comments page, which is your
    # current way of viewing a single post's details.
    redirect_to post_comments_path(@post)
  end

  # NEW ACTION: Renders the post creation form
  def new
    # We initialize a new Post object for the form helper to use
    @post = Post.new
  end

  # CREATE ACTION: Receives the submitted form data and saves it to the database
  def create
    @post = Post.new(post_params)

    # Setting temporary mock values that the form doesn't provide yet
    @post.score = 0
    @post.comments_count = 0
    @post.author = "User_#{SecureRandom.hex(4)}" # Placeholder for logged-in user

    if @post.save
      # Redirect back to the homepage feed with a success message
      redirect_to root_path, notice: "Post '#{@post.title}' successfully created!"
    else
      # If save fails, re-render the form with error messages
      # Need to explicitly render the correct view here too.
      render "posts/new", status: :unprocessable_entity
    end
  end

  def destroy
    @post.destroy!
    redirect_to root_path, notice: "Post was successfully deleted."
  end

  private

  # Fetches all posts from the database.
  def set_posts
    # Assuming 'created_at' and 'score' columns exist in the database now.
    @posts = Post.all.order(created_at: :desc)

    # Safety Check: If the table is empty, initialize to an empty array.
    # We only do this if the Post model loaded successfully.
    if @posts.nil?
        @posts = []
    end
  end

  def set_post
    @post = Post.find(params[:id])
  end

  # Strong Parameters: Defines which fields are safe to use from the form submission.
  def post_params
    params.require(:post).permit(:title, :community, :content, :url)
  end
end
