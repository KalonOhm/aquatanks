# A species, tank or person someone has starred. Only they see their list; a tank's
# total is public.
class Favourite < ApplicationRecord
  # What a user can star, by type: not themselves, their own tanks, or anything they can't see
  ALLOWED = {
    "Species" => ->(user) { Species.available_to(user) },
    "Aquarium" => ->(user) { Aquarium.visible_to(user).where.not(user_id: user.id) },
    "User" => ->(user) { User.where.not(id: user.id) },
  }.freeze

  belongs_to :user
  belongs_to :favouritable, polymorphic: true

  validates :favouritable_type, inclusion: { in: ALLOWED.keys }
end
