class SavesController < ApplicationController
    before_action :authenticate_user!
    before_action :set_post # <- Solo buscamos un Post

    def create
      # Usa find_or_create_by para evitar el error 'UNIQUE constraint failed'
      current_user.saves.find_or_create_by(post: @post)
      respond_with_turbo
    end

    def destroy
      @save = current_user.saves.find_by(post: @post)
      @save&.destroy
      respond_with_turbo
    end

    private

    # Método simple para encontrar el Post
    def set_post
      @post = Post.find(params[:post_id])
    end

    # Responde con el parcial de la estrella actualizado
    def respond_with_turbo
      respond_to do |format|
        format.turbo_stream do
          # Arregla el error 'Template is missing'
          render partial: "/saves/save_button",
                 formats: [ :html ],
                 locals: { post: @post } # <- Le pasamos 'post'
        end
        format.html { redirect_back fallback_location: root_path }
      end
    end
end
