require 'sidekiq/web'

Rails.application.routes.draw do
  mount Sidekiq::Web => '/sidekiq'

  resources :tasks
  resources :production_orders
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  root 'production_orders#index'

  namespace :api do
    namespace :v1 do
      resources :production_ordersdo do
        get :monthly_summary, on: :collection
        get :urgent_with_task_stats, on: :collection
        get :urgent_with_overdue_tasks, on: :collection
        get :dashboard, on: :collection


      end
    end
  end

end
