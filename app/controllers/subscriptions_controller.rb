class SubscriptionsController < ApplicationController
    # Requiere que el usuario inicie sesión para suscribirse
    before_action :authenticate_user!
    before_action :set_community

    # POST /communities/:community_id/subscribe
    def create
        @community.subscriptions.create(user: current_user)
        redirect_back(fallback_location: communities_path, notice: "¡Te has suscrito a #{@community.title}!")
    end

    # DELETE /c/:community_id/unsubscribe
    def destroy
        @subscription = @community.subscriptions.find_by(user: current_user)
        @subscription&.destroy # El '&.' evita errores si @subscription es nulo
        redirect_back(fallback_location: communities_path, notice: "Has cancelado la suscripción a #{@community.title}.")
    end

    private

    def set_community
    @community = Community.find_by_name!(params[:community_name])
    rescue ActiveRecord::RecordNotFound
        redirect_to root_path, alert: "Comunidad no encontrada."
    end
end
