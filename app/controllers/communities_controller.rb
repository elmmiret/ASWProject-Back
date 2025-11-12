class CommunitiesController < ApplicationController
  before_action :authenticate_user!, only: [ :new, :create ]

  # GET /communities
  def index
    @filtro_activo = "todas"

    query_logic = ->(relation) {
      relation.left_joins(:posts)
              .left_joins(:subscriptions)
              .select("communities.*,
                       COUNT(DISTINCT posts.id) AS posts_size,
                       SUM(COALESCE(posts.comments_count, 0)) AS total_comments_count,
                       COUNT(DISTINCT subscriptions.id) AS members_size")
              .group("communities.id")
              .order(name: :asc)
    }

    # ver si el usuario quiere el filtro 'suscritas' y si ha iniciado sesion
    if params[:filtro] == "suscritas" && current_user
      @communities = query_logic.call(current_user.subscribed_communities)
      @filtro_activo = "suscritas"
    else
      @communities = query_logic.call(Community.all)
    end
  end

  # GET /communities/ruby
  def show
    set_community
    @posts = apply_post_sorting(@community.posts.includes(:user), default_sort: "new")
  end

  # GET /communities/new
  def new
    @community = Community.new
  end

  # POST /communities
  def create
    @community = Community.new(community_params)
    @community.user = current_user

    if @community.save
      redirect_to communities_path, notice: "Comunidad '#{@community.title}' creada con éxito."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_community
    # Busca per 'name' (que és el teu 'id' a la ruta)
    @community = Community.find_by_name!(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Comunidad no encontrada."
    return
  end

  def community_params
    params.require(:community).permit(:name, :title, :avatar, :banner)
  end
end
