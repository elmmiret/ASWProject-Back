class Api::V1::PostsController < Api::V1::BaseController
    before_action :authenticate_user_with_api_key!, only: [ :create, :update, :destroy, :upvote, :downvote, :subscribed ]
    before_action :set_post, only: [ :show, :update, :destroy, :upvote, :downvote ]
    before_action :authorize_user!, only: [ :update, :destroy ]

    # GET /api/v1/posts
    def index
      @posts = Post.all.includes(:user, :community)
      @posts = apply_post_sorting(@posts)
      render json: @posts, each_serializer: PostSummarySerializer, scope: current_user, scope_name: :current_user
    end

    # GET /api/v1/posts/:id
    def show
      @post = Post.includes(
        :user,
        :community,
        { top_level_comments: [
          :user,
          { replies: [ :user ] }
        ] }
      ).find(params[:id])
      render json: @post, include: "**", scope: current_user, scope_name: :current_user
    end

    # POST /api/v1/posts
    def create
      @post = @current_user.posts.new(post_params)

      if @post.save
        render json: @post, status: :created
      else
        render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
      end
    end

    # PUT/PATCH /api/v1/posts/:id
    def update
      if @post.update(post_params)
        render json: @post
      else
        render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
      end
    end

    # DELETE /api/v1/posts/:id
    def destroy
      @post.destroy
      head :no_content
    end

    # POST /api/v1/posts/:id/upvote
    def upvote
      result = Vote.handle_vote_for(votable: @post, user: @current_user, new_value: 1)
      render json: { post_id: @post.id, score: @post.score }.merge(result), status: :ok
    end

    # POST /api/v1/posts/:id/downvote
    def downvote
      result = Vote.handle_vote_for(votable: @post, user: @current_user, new_value: -1)
      render json: { post_id: @post.id, score: @post.score }.merge(result), status: :ok
    end

    # GET /api/v1/posts/subscribed
    def subscribed
      subscribed_community_ids = @current_user.subscribed_communities.pluck(:id)
      @posts = Post
               .where(community_id: subscribed_community_ids)
               .includes(:user, :community)
      @posts = apply_post_sorting(@posts)
      render json: @posts, each_serializer: PostSummarySerializer, status: :ok
    end

    private

    def set_post
      @post = Post.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Post not found" }, status: :not_found
    end

    def authorize_user!
      unless @post.user == @current_user
        render json: { error: "Forbidden" }, status: :forbidden
      end
    end

    def post_params
      params.require(:post).permit(:title, :content, :url, :community_id, :image)
    end
end
