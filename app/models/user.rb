class User < ApplicationRecord
  include HasPhoto
  include Favouritable

  PER_PAGE_OPTIONS = [10, 25, 50, 100].freeze
  UNITS = { "us" => "US (gallons, inches, °F)", "metric" => "Metric (litres, cm, °C)" }.freeze
  THEMES = { "system" => "Follow my device", "light" => "Light", "dark" => "Dark" }.freeze

  validates :name, presence: true, uniqueness: true, length: { minimum: 4, maximum: 20 }
  # 254 is the longest address email itself allows
  validates :email, presence: true, uniqueness: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :bio, length: { maximum: 280 }
  has_secure_password
  # Profile picture, square; the small one is for owner lines on tank cards
  has_photo :avatar, variants: { small: [64, 64], large: [320, 320] }

  # Preferences, set on the profile page. A guest gets User.new, so these
  # column defaults double as the guest settings (see ApplicationHelper#preferences)
  validates :per_page, inclusion: { in: PER_PAGE_OPTIONS }
  validates :units, inclusion: { in: UNITS.keys }
  validates :theme, inclusion: { in: THEMES.keys }
  validates :default_water, inclusion: { in: Species::WATER_TYPES }, allow_blank: true

  # deleting a user also deletes their tanks (and, through Aquarium, what's stocked in them)
  has_many :aquariums, dependent: :destroy
  # Species this user added themselves (destroyed after their tanks, which are the only place they're stocked)
  has_many :custom_species, class_name: "Species", dependent: :destroy

  # What this user has starred (favourited_by, from Favouritable, is who has starred them)
  has_many :favourites, dependent: :destroy

  def metric?
    units == "metric"
  end
end
