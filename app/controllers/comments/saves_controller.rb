# app/controllers/comments/saves_controller.rb
class Comments::SavesController < ApplicationController
    before_action :authenticate_user!
    before_action :set_comment
  
    def create
      @save = current_user.saves.find_or_create_by(savable: @comment)
      respond_with_turbo
    end
  
    def destroy
      @save = current_user.saves.find_by(savable: @comment)
      @save&.destroy
      respond_with_turbo
    end
  
    private
  
    def set_comment
      @comment = Comment.find(params[:comment_id])
    end
  
    def respond_with_turbo
        respond_to do |format|
          format.turbo_stream do
            render partial: '../saves/save_button', locals: { savable: @comment }
          end
          format.html { redirect_back fallback_location: root_path }
        end
    end

  end