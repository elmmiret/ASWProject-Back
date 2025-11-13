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

    before_action :set_comment, only: [ :create_comment, :destroy_comment ]

    def create_comment
      # Saves a Comment. Assuming the model for comment saves is called 'CommentSave'.
      current_user.comment_saves.find_or_create_by(
        comment: @comment, 
        post: @comment.post # Important: Associate with the comment's post if necessary
      )
      respond_with_turbo_comment
    end

    def destroy_comment
      # Unsaves a Comment
      @comment_save = current_user.comment_saves.find_by(comment: @comment)
      @comment_save&.destroy
      respond_with_turbo_comment
    end

    private

    # Método simple para encontrar el Post
    def set_post
      @post = Post.find(params[ :post_id ])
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

    def set_comment
      @comment = Comment.find(params[ :comment_id ])
    end

    def respond_with_turbo_comment
        respond_to do |format|
            format.turbo_stream do
                # You must create this new partial: /saves/save_comment_button.html.erb
                render partial: "/saves/save_comment_button", 
                       formats: [ :html ], 
                       locals: { comment: @comment } # Pass the comment object
            end
            format.html { redirect_back fallback_location: root_path }
        end
    end
end

