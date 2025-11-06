Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions",
    omniauth_callbacks: "users/omniauth_callbacks"
  }

  # crea todas las rutas necesarias (index, show, new, create, edit, update, destroy)
  #Verbo HTTP,         Path (URL),         Acción del Controlador,           Helper de Path
    # GET,               /posts,                posts#index,                  posts_path
    # GET,             /posts/new,               posts#new,                  new_post_path
    # POST,              /posts,                posts#create,                 posts_path
    # GET,              /posts/:id,              posts#show,                 post_path(:id)
    # GET,             /posts/:id/edit,           posts#edit,              edit_post_path(:id)
    # PATCH/PUT,         /posts/:id,            posts#update,               post_path(:id)
    # DELETE,          /posts/:id,              posts#destroy,                post_path(:id)
  resources :posts

  # This line sets the root URL (e.g., http://localhost:3000/)
  # to be handled by the 'index' method within the 'Hello' controller.
  # root "home#index"
  root "home#index"

  get "comments/new", to: "comment#new", as: :new_comment
  post "comments", to: "comment#create", as: :comments

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # get "posts/new", to: "home#new", as: :new_post (eliminado)

  # get "comment&new", to: "comment#new", as: :new_comment (editado arriba)

  # post "posts", to: "home#create", as: :posts (eliminado)

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
