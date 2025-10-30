Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # ------------------------------------------------------------------
  # BEST FIX: Let the resources block handle ALL actions and point
  # them to the home controller.
  # ------------------------------------------------------------------
  resources :posts, only: [ :new, :create, :show, :destroy ], controller: "home" do
    resources :comments, only: [ :index, :new, :create, :destroy ]
  end
  # ------------------------------------------------------------------

  root "home#index"
end
