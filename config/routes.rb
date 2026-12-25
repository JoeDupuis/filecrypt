Rails.application.routes.draw do
  # Active Storage lets anyone, signed in or not, store files through this endpoint.
  # Uploads go through the app's own forms and API, so it stays closed.
  match "/rails/active_storage/direct_uploads", to: ->(_env) { [ 404, {}, [] ] }, via: :all

  resources :uploads
  resource :session
  resources :passwords, param: :token
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "uploads#index"

  namespace :api do
    namespace :v1 do
      resources :uploads, only: [ :index, :create ]
    end
  end

  mount MissionControl::Jobs::Engine, at: "/jobs"
end
