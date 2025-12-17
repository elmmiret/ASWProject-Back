class Api::V1::CommunitiesController < Api::V1::BaseController
  include Rails.application.routes.url_helpers
  # skip_before_action :authenticate_user_with_api_key!, only: [ :index, :show ]

  def default_url_options
    # Check the current environment to ensure the correct host is provided.
    if Rails.env.production?
      # Use the production domain you configured.
      { host: "https://projecte-asw.onrender.com" }
    else
      # Use the standard development host.
      { host: "http://localhost:3000" }
    end
  end

  # GET /api/v1/communities
  def index
    # 1. Definimos la consulta base optimizada
    base_scope = Community.left_joins(:posts, :subscriptions)
                          .select("communities.*,
                                   COUNT(DISTINCT posts.id) AS posts_size,
                                   SUM(COALESCE(posts.comments_count, 0)) AS total_comments_count,
                                   COUNT(DISTINCT subscriptions.id) AS members_size")
                          .group("communities.id")
                          .order(name: :asc)

    # 2. Aplicamos filtros
    if params[:filter] == "subscribed"
      authenticate_user_with_api_key!

      return if performed?

      @communities = base_scope.where(id: @current_user.subscribed_community_ids)

      if @communities.empty?
        return render json: {
          error: "NOT_SUBSCRIBED_COMMUNITIES",
          message: "You haven't subscribed to any communities yet."
        }, status: :not_found
      end
    else
      @communities = base_scope
    end

    # 3. Renderizamos incluyendo los métodos virtuales que HEMOS CREADO en el select
    communities_with_avatar = @communities.map do |community|
      json = community.as_json(methods: [ :posts_size, :total_comments_count, :members_size ])
      if community.avatar.attached?
        json['avatar'] = rails_blob_url(community.avatar, only_path: false)
      else
        json['avatar'] = nil
      end
      json
    end

    render json: communities_with_avatar
  end

  # GET /api/v1/communities/:id
  def show
    @community = Community.find_by_name!(params[:id])

    json_response = @community.as_json(
      include: {
        user: { only: [ :username, :id ] },
        posts: {
          include: {
            user: { only: [ :username, :avatar_url ] }
          }
        }
      }
    )
    json_response["avatar"] = rails_blob_url(@community.avatar, only_path: false) if @community.avatar.attached?
    json_response["banner"] = rails_blob_url(@community.banner, only_path: false) if @community.banner.attached?
    json_response["posts_size"] = @community.posts.count
    json_response["total_comments_count"] = @community.posts.sum(:comments_count)
    json_response["members_size"] = @community.subscriptions.count

    if json_response["posts"]
      # Iteramos sobre cada hash de post en la respuesta JSON
      json_response["posts"].each do |post_hash|
        # Buscamos el objeto ActiveRecord correspondiente para acceder al attachment
        post_obj = @community.posts.find { |p| p.id == post_hash["id"] }
        
        # Si el post tiene una imagen adjunta, generamos la URL
        if post_obj&.image&.attached?
          post_hash["image_url"] = rails_blob_url(post_obj.image, only_path: false)
        end
      end

      # Ordenamos los posts por fecha de creación (más recientes primero)
      json_response["posts"].sort_by! { |p| p["created_at"] }.reverse!
    end

    render json: json_response
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Community not found" }, status: :not_found
  end

  # POST /api/v1/communities
  def create
    @community = Community.new(community_params)
    @community.user = @current_user

    if @community.save
      render json: @community, status: :created
    else
      render json: { errors: @community.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def community_params
    # Permitimos imágenes si usas multipart/form-data, o solo texto
    params.require(:community).permit(:name, :title, :avatar, :banner)
  end
end
