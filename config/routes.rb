Rails.application.routes.draw do
  root "movies#index"

  resources :movies, only: [ :index, :show ]

  resources :showtimes, only: [ :show ] do
    resources :bookings, only: [ :create, :show ]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
