# For anything a user can star (see Favourite)
module Favouritable
  extend ActiveSupport::Concern

  included do
    has_many :favourited_by, class_name: "Favourite", as: :favouritable, dependent: :destroy
  end

  class_methods do
    # What this user has starred and can still see, newest star first
    def favourites_of(user)
      Favourite::ALLOWED.fetch(name).call(user).joins(:favourited_by)
        .where(favourites: { user_id: user.id }).order("favourites.created_at DESC")
    end
  end
end
