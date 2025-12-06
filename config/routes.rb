Rails.application.routes.draw do
  # Dashboard
  root 'dashboard#index'

  get 'login', to: 'sessions#new'
  post 'login', to: 'sessions#create'
  delete 'logout', to: 'sessions#destroy'

  get 'register', to: 'users#new'
  post 'register', to: 'users#create'
  get 'password', to: 'users#edit_password'
  patch 'password', to: 'users#update_password'

  resources :password_resets, only: [:new, :create, :edit, :update]

  namespace :admin do
    resources :users
  end

  resources :products do
    resources :sales, only: [:new, :create, :index]
  end
  resources :sales, only: [:show, :destroy]

  resources :product_categories, except: [:show]

  get 'demo/index'
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
