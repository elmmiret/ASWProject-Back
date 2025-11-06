class PostsController < ApplicationController
    # exige que un usuario esté logueado para CUALQUIER acción, excepto 'index' (ver todos) y 'show' (ver uno).
    before_action :authenticate_user!, except: [:index, :show]
    
    # busca el post por su ID antes de 'show', 'edit', 'update' y 'destroy'
    before_action :set_post, only: [:show, :edit, :update, :destroy]
  
    # GET /posts
    def index
        if user_signed_in?
            # Si el usuario está logueado, muestra solo posts de las comunidades a las que está suscrito.
            @posts = current_user.subscribed_posts.order(created_at: :desc)
        else
            # Si no está logueado, muestra todos los posts.
            @posts = Post.all.order(created_at: :desc)
        end
    end
  
    # GET /posts/1
    def show
        # @post ya está cargado gracias a 'set_post'
    end
  
    # GET /posts/new
    def new
        # Construimos el post "desde" el usuario actual
        @post = current_user.posts.new
    end
  
    # GET /posts/1/edit
    def edit
        # @post ya está cargado
        # asegurarse de que solo el autor pueda editar:
        redirect_to @post, alert: 'No autorizado' unless @post.user == current_user
    end
  
    # POST /posts
    def create
        # Construimos el post "desde" el usuario actual.
        # Esto asigna automáticamente el 'user_id' correcto.
        @post = current_user.posts.new(post_params)

         # Setting temporary mock values that the form doesn't provide yet
        @post.score = 0
        @post.comments_count = 0
        #@post.author = "#{SecureRandom.hex(4)}" # Placeholder for logged-in user
    
        if @post.save
            redirect_to root_path, notice: "Post '#{@post.title}' successfully created!"
        else
            # Si falla (ej. título vacío), vuelve a mostrar el formulario
            render :new, status: :unprocessable_entity
        end
    end
  
    # PATCH/PUT /posts/1
    def update
        # @post ya está cargado
        # asegurarse de que solo el autor pueda actualizar:
        redirect_to @post, alert: 'No autorizado' unless @post.user == current_user
      
        if @post.update(post_params)
            redirect_to @post, notice: 'Post actualizado con éxito.'
        else
            render :edit, status: :unprocessable_entity
        end
    end
  
    # DELETE /posts/1
    def destroy
        # @post ya está cargado
        # asegurarse de que solo el autor pueda eliminar:
        redirect_to @post, alert: 'No autorizado' unless @post.user == current_user
    
        @post.destroy
        redirect_to posts_path, notice: 'Post eliminado con éxito.'
    end
  
    private
  
    # Método para buscar el post (DRY - Don't Repeat Yourself)
    def set_post
        @post = Post.find(params[:id])
    end
  
    # "Strong Parameters" - Por seguridad, solo permite estos campos.
    def post_params
        # 1. Requiere el objeto 'post'
        # 2. Permite 'title', 'content', 'url' y nuestro nuevo 'community_id'
        # 3. Nota que ':author' ya NO está aquí.
        params.require(:post).permit(:title, :content, :url, :community_id)
    end
  end
