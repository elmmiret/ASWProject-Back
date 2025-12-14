# config/routes.rb
Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  # --- API ROUTES ---
  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :users, only: [ :show ] do
        collection do
          get "me"                       # Para ver el perfil (Api::V1::UsersController#me)
          put "me", to: "users#update"   # Para actualizar (Api::V1::UsersController#update)
          patch "me", to: "users#update" # Para actualizar parcial (Api::V1::UsersController#update)
          delete "me", to: "users#destroy" # Para eliminar (Api::V1::UsersController#destroy)
          get "me/posts", to: "users#me_posts"
          get "me/comments", to: "users#me_comments"
          get "me/saved_posts", to: "users#me_saved_posts"
          get "me/saved_comments", to: "users#me_saved_comments"
        end

        resources :posts, only: [ :index ], controller: "users/posts"
        resources :comments, only: [ :index ], controller: "users/comments"
      end

      resources :communities, only: [ :index, :show, :create ] do
        post "subscribe", to: "subscriptions#create"
        delete "unsubscribe", to: "subscriptions#destroy"
      end

      resources :posts, only: [ :index, :show, :create, :update, :destroy ] do
        member do
          post "upvote"
          post "downvote"
        end
        collection do
          get :subscribed
        end
        resources :comments, only: [ :index, :create ]
        resource :save, only: [ :create, :destroy ], controller: "saves"
      end

      resources :comments, only: [ :index, :show, :update, :destroy ] do
        collection do
          get 'subscribed'
        end

        member do
          post "upvote"
          post "downvote"
          post "save", to: "saves#create_comment"
          delete "save", to: "saves#destroy_comment"
        end
        collection do
          get :subscribed
        end
      end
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
