class Api::V1::CommunitiesController < Api::V1::BaseController
  before_action :authenticate_with_api_key, only: [:create]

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
    if params[:filter] == 'subscribed' && @current_user
      # Filtramos sobre el scope optimizado usando los IDs de las comunidades suscritas
      @communities = base_scope.where(id: @current_user.subscribed_community_ids)

      # --- CORRECCIÓN ERROR 500 / 404 PERSONALIZADO ---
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
    render json: @communities.as_json(methods: [:posts_size, :total_comments_count, :members_size])
  end

  # GET /api/v1/communities/:id
  def show
    @community = Community.find_by_name!(params[:id])

    # Para 'show', calculamos los contadores en tiempo real para evitar errores 500
    # si la consulta compleja falla o si el objeto se carga de forma simple.
    json_response = @community.as_json(include: { user: { only: [:username, :id] } })
    
    # Añadimos manualmente los contadores (seguro y robusto)
    json_response['posts_size'] = @community.posts.count
    json_response['total_comments_count'] = @community.posts.sum(:comments_count)
    json_response['members_size'] = @community.subscriptions.count

    render json: json_response
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Community not found" }, status: :not_found
  end

  # POST /api/v1/communities
  def create
    @community = Community.new(community_params)
    @community.user = @current_user

    if @community.save
      # --- CORRECCIÓN ERROR 500 ---
      # Al crear, devolvemos el objeto simple SIN intentar acceder a 'posts_size'
      # (porque una comunidad nueva siempre tiene 0 posts y 0 miembros)
      render json: @community, status: :created
    else
      render json: { errors: @community.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def community_params
    # Permitimos imágenes si usas multipart/form-data, o solo texto
    params.require(:community).permit(:name, :title, :description, :avatar, :banner)
  end
end