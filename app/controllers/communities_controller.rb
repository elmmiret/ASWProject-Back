class CommunitiesController < ApplicationController
  before_action :authenticate_user!, only: [ :new, :create ]

  # GET /communities
  def index
    @filtro_activo = 'todas'

    # ver si el usuario quiere el filtro 'suscritas' y si ha iniciado sesion
    if params[:filtro] == 'suscritas' && current_user
      @communities = current_user.subscribed_communities.includes(:posts, :members).order(name: :asc)
      @filtro_activo = 'suscritas'
    else
      @communities = Community.includes(:posts, :members).order(name: :asc)
    end
  end

  # GET /communities/ruby
  def show
    @community = Community.find_by_name!(params[:name])

    @posts = @community.posts.order(created_at: :desc)

  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Comunidad no encontrada."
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

  def community_params
    params.require(:community).permit(:name, :title, :avatar, :banner)
  end
end
