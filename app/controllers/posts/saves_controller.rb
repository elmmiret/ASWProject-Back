# app/controllers/posts/saves_controller.rb
class Posts::SavesController < ApplicationController
    before_action :authenticate_user!
    before_action :set_post
  
    def create
      @save = current_user.saves.find_or_create_by(savable: @post)
      respond_with_turbo
    end
  
    def destroy
      @save = current_user.saves.find_by(savable: @post)
      @save&.destroy
      respond_with_turbo
    end
  
    private
  
    def set_post
      @post = Post.find(params[:post_id])
    end
  
    def respond_with_turbo
        respond_to do |format|
          # Responde a la petición de Turbo
          format.turbo_stream do
            # Vuelve a renderizar el parcial. Como el parcial tiene un turbo_frame_tag
            # con un ID, Turbo lo usará para reemplazar el contenido antiguo.
            render partial: '../saves/save_button', locals: { savable: @post }
          end
          # Fallback para navegadores sin JS
          format.html { redirect_back fallback_location: root_path }
        end
    end

  end