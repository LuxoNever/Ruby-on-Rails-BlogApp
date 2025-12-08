Rails.application.routes.draw do
  devise_for :users
  
  # Ruta manual para logout si hay problemas
  devise_scope :user do
    get '/users/sign_out' => 'devise/sessions#destroy'
  end

  resources :articles do
    member do
      patch :publish
      patch :unpublish
    end
  end
  
  root 'articles#index'
  
  get '/dashboard', to: 'dashboard#index', as: 'dashboard'
end