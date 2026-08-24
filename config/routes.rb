Rails.application.routes.draw do
  # Public routes
  root "status#index"
  get "services/:slug", to: "status#show", as: :service_detail
  get "incidents/:id", to: "incidents#show", as: :incident

  # Admin routes
  namespace :admin do
    get "login", to: "sessions#new", as: :login
    post "login", to: "sessions#create"
    delete "logout", to: "sessions#destroy", as: :logout

    get "/", to: "dashboard#index", as: :dashboard

    resources :services, except: [:show] do
      resources :incidents, only: [:index, :new, :create], module: :services
    end

    resources :incidents, only: [:show, :edit, :update, :destroy] do
      resources :updates, only: [:create], module: :incidents
    end
  end

  # Health check
  get "health", to: proc { [200, { "content-type" => "text/plain" }, ["ok"]] }
end
