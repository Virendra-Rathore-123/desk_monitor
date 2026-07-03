Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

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

      resources :employees
      resources :cameras
    end
  end
end
