class SpeciesController < ApplicationController
  # Official species (from the Wikipedia scrape) are read-only here. Logged-in
  # users can add custom species and change or delete only their own.
  before_action :require_user, only: %i[ new create edit update destroy add add_to_tank ]
  before_action :set_species, only: %i[ show edit update destroy ]
  before_action :require_visible, only: %i[ show ]
  before_action :require_editable, only: %i[ edit update destroy ]

  # GET /species
  # Optional filters: ?q= (search any name), ?category=, ?water=, ?fits=1 (one of my tanks), ?favourites=1, plus ?page= / ?per_page=
  def index
    # No water param at all means "use my default"; a blank one means the user picked "Any"
    @water = params.key?(:water) ? params[:water] : helpers.preferences.default_water

    sort = helpers.preferences.scientific_names_first ? Arel.sql("COALESCE(taxonomic_name, common_name)") : :common_name
    species = Species.available_to(helpers.current_user).search(params[:q]).order(sort)
    species = species.where(category: params[:category]) if params[:category].in?(Species::CATEGORIES)
    species = species.where(preferred_water: @water) if @water.in?(Species::WATER_TYPES)
    # The filter is only offered to someone with a tank to fit
    @tanks = helpers.current_user&.aquariums.to_a.select(&:species_water)
    species = species.fitting(@tanks) if @tanks.any? && params[:fits].present?
    species = species.where(id: Species.favourites_of(helpers.current_user).reorder(nil)) if helpers.logged_in? && params[:favourites].present?
    @species_list = paginate(species)
  end

  # GET /species/1
  def show
    viewer = helpers.current_user
    if viewer
      mine = { aquarium: viewer.aquariums }
      @my_stock = @species.aquarium_species.living.where(mine).includes(aquarium: :user)
      @my_plans = @species.planned_species.where(mine).includes(aquarium: :user)
    end
    @kept_in = @species.aquarium_species.living.joins(:aquarium).merge(Aquarium.where(public: true))
      .includes(aquarium: [:user, { photo_attachment: :blob }]).order("aquariums.created_at DESC")
    @kept_with = @species.often_kept_with.limit(6)
  end

  # GET /species/1/add — choose a tank, how many, and stock or plan. The website shows it in a
  # dialog (shared/_add_sheet), the phone apps as a screen. ?return_to= is the page to go back to.
  def add
    @species = Species.available_to(helpers.current_user).find(params[:id])
    # Each tank with its stocking: first the ones this species suits, and of those the ones with room
    tanks = helpers.current_user.aquariums.includes(:user, aquarium_species: :species, planned_species: :species)
    @choices = tanks.map { |tank| [tank, Stocking.new(tank, stocked: tank.aquarium_species, planned: tank.planned_species)] }
      .sort_by do |tank, stocking|
        full = stocking.exact_percent + stocking.percent_each(@species).to_f > 100
        [helpers.species_warnings(tank, @species).size, full ? 1 : 0, tank.display_name.downcase]
      end
  end

  # POST /species/1/add
  def add_to_tank
    species = Species.available_to(helpers.current_user).find(params[:id])
    aquarium = helpers.current_user.aquariums.find(params[:aquarium_id])
    count = params[:count].to_i
    planning = params[:list] == "plan"
    entry = aquarium.add_species(species, count:, plan: planning)

    message = if entry.errors.empty?
      { notice: "Added #{count} #{helpers.species_name(species)} to #{'the plan for ' if planning}#{aquarium.display_name}." }
    else
      { alert: entry.errors.full_messages.to_sentence }
    end
    # url_from drops an address on another site
    redirect_to url_from(params[:return_to]) || species_path(species), **message
  end

  # GET /species/new — a custom species. ?aquarium_id= (from a tank's add box)
  # stocks one in that tank once it's saved.
  def new
    @species = Species.new(preferred_water: own_aquarium&.species_water)
  end

  # GET /search_species?term=&water=&strict=
  # Used by the tank page's search-as-you-type. Species suited to `water`
  # (a Species::WATER_TYPES value, usually the tank's) come first; with
  # strict=1 (the "strict add search" preference) they're the only ones.
  def search
    return render json: [] if params[:term].to_s.strip.length < 2

    water = params[:water].presence_in(Species::WATER_TYPES)
    @species_list = Species.available_to(helpers.current_user).search(params[:term])
    if water && params[:strict].present?
      @species_list = @species_list.where(preferred_water: water)
    elsif water
      # (in_order_of returns nothing at all when given an empty list, hence the if)
      @species_list = @species_list.in_order_of(:preferred_water, [water], filter: false)
    end
    @species_list = @species_list.order(:common_name).limit(25)
    render json: @species_list.map { |species|
      {
        id: species.id,
        text: helpers.species_name(species),
        other_name: helpers.species_other_name(species),
        kind: helpers.species_kind(species),
        suits_water: water.nil? || species.preferred_water == water,
      }
    }
  end

  # GET /species/1/edit
  def edit
  end

  # POST /species or /species.json
  def create
    @species = helpers.current_user.custom_species.new(species_params)

    respond_to do |format|
      if @species.save
        aquarium = own_aquarium
        aquarium&.aquarium_species&.create!(species: @species, count: 1)
        format.html do
          if aquarium
            redirect_to stock_aquarium_path(aquarium), notice: "Added your custom species #{@species.common_name.presence || @species.taxonomic_name}."
          else
            redirect_to species_url(@species), notice: "Custom species added."
          end
        end
        format.json { render :show, status: :created, location: @species }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @species.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /species/1 or /species/1.json
  def update
    respond_to do |format|
      if @species.update(species_params)
        format.html { redirect_to species_url(@species), notice: "Custom species updated." }
        format.json { render :show, status: :ok, location: @species }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @species.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /species/1 or /species/1.json
  def destroy
    @species.destroy

    respond_to do |format|
      format.html { redirect_to species_index_url, notice: "Custom species deleted." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_species
      @species = Species.find(params[:id])
    end

    def require_visible
      redirect_to species_index_path, alert: "That species isn't available." unless @species.visible_to?(helpers.current_user)
    end

    def require_editable
      return if @species.editable_by?(helpers.current_user)

      message = @species.official? ? "Catalog species come from Wikipedia and can't be edited here (see the FAQ)." : "You can only change your own custom species."
      redirect_to species_url(@species), alert: message
    end

    # The tank named by ?aquarium_id= (or the form's hidden field), if it's the current user's
    def own_aquarium
      id = params[:aquarium_id].presence
      id && helpers.current_user&.aquariums&.find_by(id: id)
    end

    # Only allow a list of trusted parameters through.
    def species_params
      params.require(:species).permit(:common_name, :alias_list, :taxonomic_name, :category, :image_url, :size, :other_remarks, :preferred_water)
    end
end
