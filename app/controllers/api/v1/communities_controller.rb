class Api::V1::CommunitiesController < Api::V1::BaseController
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
end
