class Api::V1::SavesController < Api::V1::BaseController
    before_action :authenticate_with_api_key
    before_action :set_savable
  
    # POST /api/v1/saves
    # Body JSON: { "post_id": 1 } o { "comment_id": 2 }
    def create
      save = @current_user.saves.find_or_create_by(savable: @savable)
      render json: { message: "Item saved successfully", saved: true }, status: :ok
    end
  
    # DELETE /api/v1/saves
    def destroy
      save = @current_user.saves.find_by(savable: @savable)
      if save&.destroy
        render json: { message: "Item unsaved successfully", saved: false }, status: :ok
      else
        render json: { error: "Save not found" }, status: :not_found
      end
    end
  
    private
  
    def set_savable
      if params[:post_id]
        @savable = Post.find(params[:post_id])
      elsif params[:comment_id]
        @savable = Comment.find(params[:comment_id])
      else
        render json: { error: "Missing post_id or comment_id parameter" }, status: :bad_request
      end
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Item not found" }, status: :not_found
    end
  end