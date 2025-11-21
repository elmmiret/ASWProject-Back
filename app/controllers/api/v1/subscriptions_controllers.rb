class Api::V1::SubscriptionsController < Api::V1::BaseController
    before_action :authenticate_with_api_key
    before_action :set_community
  
    # POST /api/v1/communities/:community_name/subscribe
    def create
      @community.subscriptions.find_or_create_by(user: @current_user)
      render json: { message: "Subscribed to #{@community.name}", subscribed: true }
    end
  
    # DELETE /api/v1/communities/:community_name/unsubscribe
    def destroy
      subscription = @community.subscriptions.find_by(user: @current_user)
      if subscription&.destroy
        render json: { message: "Unsubscribed from #{@community.name}", subscribed: false }
      else
        render json: { error: "Not subscribed" }, status: :not_found
      end
    end
  
    private
  
    def set_community
      @community = Community.find_by_name!(params[:community_id])
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Community not found" }, status: :not_found
    end
  end