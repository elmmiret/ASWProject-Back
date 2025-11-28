class Api::V1::CommunitiesController < Api::V1::BaseController
    before_action :authenticate_user_with_api_key!, only: [ :create ]

    # GET /api/v1/communities
    def index
      @communities = Community.all.order(name: :asc)
      render json: @communities
    end

    # GET /api/v1/communities/:name
    def show
      # Buscamos por nombre (ej. 'ruby') como en la web
      @community = Community.find_by_name!(params[:id])
      render json: @community.as_json(include: {
        user: { only: [ :username, :id ] } # Incluimos info del creador
      })
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Community not found" }, status: :not_found
    end

    # POST /api/v1/communities
    def create
      @community = Community.new(community_params)
      @community.user = current_user

      if @community.save
        render json: @community, status: :created
      else
        render json: { errors: @community.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def community_params
      params.require(:community).permit(:name, :description, :title)
    end
end
