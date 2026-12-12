# A species the owner is thinking of adding to a tank, and how many. Kept apart
# from aquarium_species, so nothing planned is ever counted as living there.
class PlannedSpecies < ApplicationRecord
  belongs_to :aquarium
  belongs_to :species
  validates :count, numericality: { only_integer: true, greater_than: 0 }
  validates :note, length: { maximum: 140 }

  # Adds these to what's already in the tank and drops them from the plan
  def move_to_stock!
    transaction do
      entry = aquarium.aquarium_species.find_or_initialize_by(species: species)
      entry.update!(count: entry.count.to_i + count)
      destroy!
    end
  end
end
