class Api::V1::SearchController < Api::V1::BaseController
  def index
    query = params[:q]

    page = params[:page].to_i > 0 ? params[:page].to_i : 1
    per_page = params[:per_page].to_i > 0 ? params[:per_page].to_i : 10

    if query.present?
      search_term = "%#{query.downcase}%"

      @posts = Post.where("LOWER(title) LIKE ? OR LOWER(content) LIKE ?", search_term, search_term)
                  .includes(:user, :community)
      @comments = Comment.where("LOWER(content) LIKE ?", search_term)
                  .includes(:user, post: [ :community ])
      default_sort = "top"
      sort_order = params.fetch(:sort, default_sort)
      case sort_order
      when "new"
        @posts = @posts.order(created_at: :desc)
        @comments = @comments.order(created_at: :desc)
      when "old"
        @posts = @posts.order(created_at: :asc)
        @comments = @comments.order(created_at: :asc)
      when "top"
        @posts = @posts.order(score: :desc)
        @comments = @comments.order(score: :desc)
      else
        @posts = @posts.order(score: :desc)
        @comments = @comments.order(score: :desc)
      end

      @posts = @posts.page(page).per(per_page)
      @comments = @comments.page(page).per(per_page)
    else
      @posts = Post.none
      @comments = Comment.none
    end

    render json: {
      posts: ActiveModel::Serializer::CollectionSerializer.new(
        @posts,
        serializer: PostSummarySerializer
      ),
      comments: ActiveModel::Serializer::CollectionSerializer.new(
        @comments,
        serializer: CommentSummarySerializer
      ),
      meta: build_pagination_meta(@posts, @comments)
    }, status: :ok
  end

  private

  # Helper to build unified pagination metadata
  def build_pagination_meta(posts, comments)
    # The total count is the sum of total posts and total comments found
    total_count = posts.total_count + comments.total_count

    # Simple calculation for total pages based on the larger collection's count
    total_pages = [ posts.total_pages, comments.total_pages ].max

    {
      current_page: posts.current_page,
      per_page: posts.limit_value,
      total_pages: total_pages,
      total_count: total_count
    }
  end
end
