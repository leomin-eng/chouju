Rails.application.routes.draw do
  root "home#index"
  devise_for :users, controllers: { sessions: "users/sessions", registrations: "users/registrations" }
    devise_scope :user do
    post "guest_sign_in", to: "guest_sessions#create", as: :guest_sign_in
    post "guest_admin_sign_in", to: "guest_sessions#create_admin", as: :guest_admin_sign_in
  end
  resources :health_records
  resources :medical_checkups do
  resources :checkup_results, only: [ :new, :create, :edit, :update, :destroy ]
  end
  resources :checkup_results, only: [ :index ]

  resource :account, only: %i[show edit update]

  resources :appointments do
    get :calendar, on: :collection
  end

  namespace :admin do
    resources :users, only: %i[index show edit update destroy]
    resources :health_records, only: %i[index show destroy]
    resources :medical_checkups, only: %i[index show destroy]
    resources :appointments, only: %i[index show destroy]
  end






  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
