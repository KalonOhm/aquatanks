class Aquarium < ApplicationRecord
  # Tank form label => the matching Species#preferred_water value
  WATER_TYPES = {
    "Freshwater" => "freshwater",
    "Saltwater" => "saltwater",
    "Brackish Water" => "brackish_water",
  }.freeze

  include HasPhoto
  include SetupDate

  belongs_to :user
  # The tank's profile picture: card size for lists, large for the tank page
  has_photo :photo, variants: { card: [576, 432], large: [1200, 900] }
  # More photos of the setup and livestock, shown on the tank page. thumb is
  # cropped for the grid; full keeps the whole picture for viewing.
  GALLERY_LIMIT = 30
  has_photos :gallery_photos, limit: GALLERY_LIMIT,
    variants: { thumb: [480, 360], full: { resize_to_limit: [1600, 1600] } }
  has_many :aquarium_species, dependent: :destroy
  has_many :species, through: :aquarium_species
  has_many :planned_species, dependent: :destroy

  validates :name, length: { maximum: 60 }
  validates :description, length: { maximum: 280 }

  # Public tanks, plus the viewer's own private ones
  scope :visible_to, ->(user) { where(public: true).or(where(user_id: user&.id)) }

  # The name its owner gave it, or "Kalon's aquarium" for a tank without one
  def display_name
    name.presence || "#{user.name}'s aquarium"
  end

  # The tank's water type in Species#preferred_water form: "Brackish Water" => "brackish_water"
  def species_water
    WATER_TYPES[water_type]
  end

  # Whether a species' preferred water matches this tank's. Unknown on either
  # side counts as suiting, so only a definite mismatch gets flagged.
  def suits?(species)
    species.preferred_water.blank? || species_water.blank? || species.preferred_water == species_water
  end

  # Whether a fish or amphibian will clearly get too big for this tank. Goes by the
  # species' own minimum tank size when there is one. Otherwise its adult length may
  # be up to a third of the tank's, guessed from the volume for a tank twice as long
  # as it is wide and high. Like suits?, unknowns count as fine.
  CUBIC_INCHES_PER_GALLON = 231
  def outgrown_by?(species)
    return false unless size&.positive? && species.category.in?(%w[fish amphibian])
    return species.min_tank_gallons > size if species.min_tank_gallons
    return false unless species.adult_length_cm

    tank_inches = Math.cbrt(size.to_f * CUBIC_INCHES_PER_GALLON * 4)
    species.adult_length_cm.to_f / Units::CM_PER_INCH > tank_inches / 3
  end

  def visible_to?(user)
    public? || self.user == user
  end
end
