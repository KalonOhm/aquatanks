# The species a tank's owner is considering (PlannedSpecies), on the Stock tab.
# Adding to the plan goes through aquariums#add_species, like adding to the stock.
class PlannedSpeciesController < ApplicationController
  before_action :require_user
  before_action :set_planned_species

  # PATCH /aquariums/1/planned_species/5 — a new count or note
  def update
    if @planned_species.update(params.require(:planned_species).permit(:count, :note))
      redirect_to stock_aquarium_path(@aquarium), notice: "Plan updated."
    else
      redirect_to stock_aquarium_path(@aquarium), alert: @planned_species.errors.full_messages.to_sentence
    end
  end

  # POST /aquariums/1/planned_species/5/stock — they've arrived
  def stock
    @planned_species.move_to_stock!
    redirect_to stock_aquarium_path(@aquarium), notice: "Moved #{@planned_species.count} #{species_name} to the stock."
  end

  # DELETE /aquariums/1/planned_species/5
  def destroy
    @planned_species.destroy
    redirect_to stock_aquarium_path(@aquarium), notice: "Took #{species_name} off the plan."
  end

  private
    # Only your own tanks; anyone else's is not found
    def set_planned_species
      @aquarium = helpers.current_user.aquariums.find(params[:aquarium_id])
      @planned_species = @aquarium.planned_species.find(params[:id])
    end

    def species_name
      helpers.species_name(@planned_species.species)
    end
end
