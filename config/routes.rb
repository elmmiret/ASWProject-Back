# config/routes.rb
Rails.application.routes.draw do
  # --- API ROUTES ---
  namespace :api, defaults: { format: :json } do
    namespace :v1 do
        resources :users, only: [ :show ] do
          get "me", on: :collection
        end
      # Other API resources ...
    end
  end

  get "users/profile"

  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions",
    omniauth_callbacks: "users/omniauth_callbacks"
  }
  get "/u/:id", to: "users#profile", as: "user"

  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"

  resources :communities, path: "communities", param: :name, only: [ :index, :show, :new, :create ] do
    post "subscribe", to: "subscriptions#create", as: "subscribe"
    delete "unsubscribe", to: "subscriptions#destroy", as: "unsubscribe"
  end

  resources :posts, only: [ :index, :new, :create, :show, :destroy, :edit, :update ], controller: "posts" do
    member do
      post "upvote"
      post "downvote"
    end

    get "comments", to: "posts#comments_index", as: "comments"

    # POST SAVE/UNSAVE ROUTE (Maps to SavesController#create and #destroy)
    # NOTE: I am removing the erroneous nested block from here.
    resource :save, only: [ :create, :destroy ], controller: "saves"

    resources :comments, only: [ :create, :destroy, :edit, :update ] do
      member do
        post "upvote"
        post "downvote"
      end
      get "save", to: redirect("/"), status: 307 # Prevents accidental GET requests

      post "save", to: "saves#create_comment", as: :save_comment_toggle
      delete "save", to: "saves#destroy_comment", as: :unsave_comment_toggle
    end
  end
end
