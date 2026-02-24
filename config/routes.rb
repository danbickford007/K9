require "sidekiq/web"
require "rack/auth/basic"

Rails.application.routes.draw do
  # Sidekiq Web UI: in production set SIDEKIQ_WEB_USER and SIDEKIQ_WEB_PASSWORD
  if Rails.env.production?
    Sidekiq::Web.use(Rack::Auth::Basic) do |user, password|
      u = ENV["SIDEKIQ_WEB_USER"].to_s
      p = ENV["SIDEKIQ_WEB_PASSWORD"].to_s
      u.present? && p.present? &&
        ActiveSupport::SecurityUtils.secure_compare(u, user) &&
        ActiveSupport::SecurityUtils.secure_compare(p, password)
    end
  end
  mount Sidekiq::Web => "/sidekiq"

  resources :sniffs do
    resources :kibbles
  end
  mount ActionCable.server => "/cable"

  get "dashboard/home"
  get "sniff", controller: "dashboard", action: "sniff", as: :dashboard_sniff

  root to: "dashboard#home"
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
