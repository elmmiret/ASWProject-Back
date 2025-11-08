# app/controllers/home_controller.rb

class HomeController < ApplicationController
  before_action :set_posts, only: [ :index ]
  # Runs before the index action to ensure all posts are fetched.

  # Renders the main feed: app/views/home/index.html.erb
  def index
    # @posts is now set by set_posts, which fetches from the database.
  end

  private

  def set_posts
    # Assuming 'created_at' and 'score' columns exist in the database now.
    # @posts = Post.all.order(created_at: :desc)
    @posts =  Post.includes(:community).all.order(created_at: :desc)

    # Safety Check: If the table is empty, initialize to an empty array.
    # We only do this if the Post model loaded successfully.
    if @posts.nil?
        @posts = []
    end
  end

  def post_params
    params.require(:post).permit(:title, :community, :content, :url)
  end
end
