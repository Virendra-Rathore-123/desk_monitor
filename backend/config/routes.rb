Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  mount ActionCable.server => "/cable"

  devise_for :admins,
             path: "api/v1/auth",
             defaults: { format: :json },
             controllers: {
               sessions: "api/v1/auth/sessions"
             },
             path_names: {
               sign_in: "login",
               sign_out: "logout"
             }

  namespace :api do
    namespace :v1 do
      namespace :auth do
        get "me", to: "me#show"
      end

      get "dashboard", to: "dashboard#show"
      resources :employees
      resources :cameras
      resources :desks
      resources :desk_assignments, only: [:index, :create, :destroy]
      resources :detections, only: [:create]
      resources :notifications, only: [:index]
    end
  end
end
