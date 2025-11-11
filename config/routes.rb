Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions"
  }

  # Invitation acceptance routes
  get "invitations/:token", to: "invitations#show", as: :invitation
  post "invitations/:token/accept", to: "invitations#accept", as: :accept_invitation

  # Admin namespace
  namespace :admin do
    get "/", to: "dashboard#index", as: :dashboard

    resources :municipalities do
      resources :users, only: [ :index, :show ] do
        member do
          patch :verify
          patch :unverify
          patch :promote
          patch :demote
        end
      end

      resources :invitations, only: [ :index, :new, :create, :destroy ] do
        member do
          post :resend
        end
      end
    end
  end

  # get "up" => "rails/health#show", as: :rails_health_check
  root "pages#home"
end
