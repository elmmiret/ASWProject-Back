# app/controllers/home_controller.rb

class HomeController < ApplicationController
  before_action :set_posts, only: [ :index ]
  # Runs before the index action to ensure all posts are fetched.

  # Renders the main feed: app/views/home/index.html.erb
  def index
    @subscribed_status = (params[:subscribed] == "false")
    @comments = []
    @active_view = params[:view].presence || "posts"

    if params[:query].present?
        @query = params[:query]

        search_scope = Post.includes(:user, :community).where("title LIKE ? OR content LIKE ?", "%#{@query}%", "%#{@query}%")
        @posts = apply_post_sorting(search_scope)

        @comments = Comment.includes(:user, :post, :replies).where(parent_id: nil).where("content LIKE ?", "%#{@query}%").order(created_at: :desc)
    elsif current_user && @subscribed_status
        subscribed_community_ids = current_user.subscribed_communities.pluck(:id)
        subscribed_posts_scope = Post.includes(:user, :community).where(community_id: subscribed_community_ids)
        @posts = apply_post_sorting(subscribed_posts_scope)
    end

    if @active_view == "posts"
      posts_scope = Post.includes(:user, :community)
      @posts = apply_post_sorting(posts_scope)

      # Only load comments for the combined feed view if a search query was active.
      @comments = params[:query].present? ? apply_comment_sorting(comments_scope) : []
    else
      comments_scope = Comment.includes(:user, :post, :replies).where(parent_id: nil)
      @comments = apply_comment_sorting(comments_scope)
      @posts = []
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
