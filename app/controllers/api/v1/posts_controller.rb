class Api::V1::PostsController < Api::V1::BaseController
    # Requiere API Key solo para crear
    before_action :authenticate_with_api_key, only: [:create]
  
    # GET /api/v1/posts
    def index
      @posts = Post.all.order(created_at: :desc)
      render json: @posts.as_json(include: {
        user: { only: [:username, :avatar_url] },
        community: { only: [:name, :title] }
      })
    end
  
    # GET /api/v1/posts/:id
    def show
      @post = Post.find(params[:id])
      render json: @post.as_json(include: :comments)
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Post not found" }, status: :not_found
    end
  
    # POST /api/v1/posts
    def create
      # Asocia el post al usuario dueño de la API Key (@current_user viene del BaseController)
      @post = @current_user.posts.new(post_params)
      
      if @post.save
        render json: @post, status: :created
      else
        render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
      end
    end
  
    private
  
    def post_params
      params.require(:post).permit(:title, :content, :url, :community_id)
    end
  end