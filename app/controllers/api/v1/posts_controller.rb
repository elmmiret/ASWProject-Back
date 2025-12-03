class Api::V1::PostsController < Api::V1::BaseController
    before_action :authenticate_user_with_api_key!, only: [ :create, :update, :destroy, :upvote, :downvote ]
    before_action :set_post, only: [ :show, :update, :destroy, :upvote, :downvote ]
    before_action :authorize_user!, only: [ :update, :destroy ]

    # GET /api/v1/posts
    def index
      @posts = Post.all
      @posts = apply_post_sorting(@posts)
      render json: @posts.as_json(include: {
        user: { only: [ :username, :avatar_url ] },
        community: { only: [ :name, :title ] }
      })
    end

    # GET /api/v1/posts/:id
    def show
      render json: @post.as_json(include: :comments)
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

    def upvote
      handle_api_vote(@post, 1)
    end

    def downvote
      handle_api_vote(@post, -1)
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

  def handle_api_vote(votable, new_value)
      vote = votable.votes.find_by(user: current_user)

      if vote
        if vote.value == new_value # Case 1: Already voted in this direction (UNDO)
          vote.destroy
          # Successful deletion/removal: Respond with 200 OK
          render json: { message: "Voto eliminado con éxito." }, status: :ok
        else # Case 2: Voted in the opposite direction (FLIP)
          vote.update!(value: new_value)
          # Successful update: Respond with 200 OK
          render json: { message: "Voto cambiado con éxito." }, status: :ok
        end
      else # Case 3: No previous vote (CREATE)
        votable.votes.create!(user: current_user, value: new_value)
        # Successful creation: Respond with 201 Created
        render json: { message: "Voto emitido con éxito." }, status: :created
      end
    rescue StandardError => e
      # Error response: 422 Unprocessable Entity or 500 Internal Server Error
      render json: { error: "Error al votar: #{e.message}" }, status: :unprocessable_entity
    end
end
