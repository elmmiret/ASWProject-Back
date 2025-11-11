# app/controllers/home_controller.rb

class HomeController < ApplicationController
  before_action :set_posts, only: [ :index ]
  # Runs before the index action to ensure all posts are fetched.

  # Renders the main feed: app/views/home/index.html.erb
  def index
    if params[:query].present?
      @query = params[:query]
      
      search_scope = Post.includes(:user, :community).where("title LIKE ? OR content LIKE ?", "%#{@query}%", "%#{@query}%")
      @posts = apply_post_sorting(search_scope)
      
      @comments = Comment.includes(:user, :post, :replies).where(parent_id: nil).where("content LIKE ?", "%#{@query}%").order(created_at: :desc)
    else
      @comments = []
    end
  end

  private

  def set_posts
    unless params[:query].present?
      @posts = apply_post_sorting(Post.includes(:user, :community).all, default_sort: "new")
    end
  end

  def post_params
    params.require(:post).permit(:title, :community, :content, :url)
  end
end
