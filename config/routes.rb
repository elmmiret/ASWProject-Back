# config/routes.rb
Rails.application.routes.draw do
  get "users/profile"

  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions",
    omniauth_callbacks: "users/omniauth_callbacks"
  }
  get "/u/:id", to: "users#profile", as: "user"

  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"

  resources :communities, path: 'communities', param: :name, only: [:index, :show, :new, :create] do
    post 'subscribe', to: 'subscriptions#create', as: 'subscribe'
    delete 'unsubscribe', to: 'subscriptions#destroy', as: 'unsubscribe'
  end

  resources :posts, only: [ :index, :new, :create, :show, :destroy ], controller: "posts" do
    member do
      post "upvote"
      post "downvote"
    end
    # NEW CUSTOM ROUTE: Maps /posts/:post_id/comments to PostsController#comments_index
    # This generates the helper post_comments_path(post)
    get "comments", to: "posts#comments_index", as: "comments"

    # We keep this for the actual comment creation (new/create) and deletion (destroy) logic,
    # which is handled by the CommentsController.
    resources :comments, only: [ :create, :destroy ] do
      member do
        post "upvote"
        post "downvote"
      end
    end
  end


  resources :communities, path: "communities", param: :name, only: [ :index, :show, :new, :create ]
end
