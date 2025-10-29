Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  get "posts/new", to: "home#new", as: :new_post

  post "posts", to: "home#create", as: :posts

  # This line sets the root URL (e.g., http://localhost:3000/)
  # to be handled by the 'index' method within the 'Hello' controller.
  #
  resources :posts, only: [ :new, :create, :show ] do
    # Nested resource for Comments, defining routes like:
    # GET /posts/:post_id/comments (post_comments_path) -> comment#index
    # GET /posts/:post_id/comments/new (new_post_comment_path) -> comment#new
    # POST /posts/:post_id/comments (post_comments_path) -> comment#create
    resources :comments, only: [ :index, :new, :create, :destroy ]
  end
  # root "hello#index"

  root "home#index"

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
