module FavouritesHelper
  # Whether the viewer has starred it. All their stars are read at once, so a list doesn't query per item.
  def favourite?(record)
    @favourite_keys ||= current_user.favourites.pluck(:favouritable_type, :favouritable_id).to_set
    @favourite_keys.include?([record.class.name, record.id])
  end

  # Whether to offer the button: the same rules as Favourite::ALLOWED, for something already on the page
  def can_favourite?(record)
    return false unless logged_in?

    case record
    when Species then record.official? || record.user_id == current_user.id
    when Aquarium then record.user_id != current_user.id
    when User then record != current_user
    end
  end

  def favourite_name(record)
    case record
    when Species then species_name(record)
    when Aquarium then record.display_name
    when User then record.name
    end
  end
end
