Rails.application.routes.draw do
  # "species" is uncountable, so the list page's helper is species_index_path
  resources :species do
    member do
      get 'add'
      post 'add', action: :add_to_tank
    end
  end
  resources :users, except: [:new] do
    get 'avatar/:variant', action: :avatar, on: :member, as: :avatar
  end
  resources :aquariums do
    member do
      # The tank page's other tabs; Overview is the tank's own address
      get 'stock'
      get 'photos'
      # Uploaded pictures are served through these, not Active Storage's routes (see ApplicationController#send_photo)
      get 'photo/:variant', action: :photo, as: :photo
      # The tank's gallery: view one photo, upload more, delete one, or make one the main photo
      get 'gallery/:photo_id/:variant', action: :gallery_photo, as: :gallery_photo
      get 'gallery/:photo_id', action: :show_gallery_photo, as: :show_gallery_photo
      post 'gallery', action: :add_gallery_photos, as: :gallery_photos
      delete 'gallery/:photo_id', action: :remove_gallery_photo, as: :remove_gallery_photo
      patch 'gallery/:photo_id/feature', action: :feature_gallery_photo, as: :feature_gallery_photo
      post 'add_species'
      delete 'remove_species'
    end
    # Species being considered for the tank (added through add_species with list=plan)
    resources :planned_species, only: %i[ update destroy ] do
      post 'stock', on: :member
    end
  end


  resources :favourites, only: %i[ index create ]
  # By what's starred rather than the favourite's own id, like create
  delete 'favourites', to: 'favourites#destroy'

  root to: "pages#home"
  get '/faq', to: "pages#faq"
  get '/login', to: "sessions#new"
  post '/login', to: "sessions#create"
  delete '/logout', to: "sessions#destroy"
  get '/sign-up', to: "users#new"
  # The signed-in user's own page, at an address that's the same for everyone (a phone app tab)
  get '/me', to: "users#me"

  get 'search_species', to: 'species#search'

  # Every design-system component on one page, for building and checking the look
  get "style-guide", to: "style_guide#show" if Rails.env.local?


end
