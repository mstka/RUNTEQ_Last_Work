Rails.application.routes.draw do
  root "static_pages#top"
  get "terms", to: "static_pages#terms"
  get "privacy", to: "static_pages#privacy"

  get "signup", to: "users#new"
  post "signup", to: "users#create"
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  resource :dashboard, only: :show
  resource :mypage, only: :show
  resource :password, only: %i[edit update]

  resources :questions, only: %i[index show update] do
    scope module: :questions do
      resources :documents, only: %i[create update]
      resources :answers, only: [] do
        member do
          patch :exclude
          patch :restore
        end
      end
    end
  end
  resources :documents, only: %i[index edit update destroy]
  resources :members, only: %i[index show]

  namespace :slack do
    resources :events, only: :create
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
