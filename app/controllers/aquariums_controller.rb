class AquariumsController < ApplicationController
  before_action :require_user, only: %i[ new create ]
  before_action :set_aquarium, except: %i[ index new create ]
  before_action :require_visible, except: %i[ index new create ]
  before_action :require_owner, only: %i[ edit update destroy add_species remove_species add_gallery_photos remove_gallery_photo feature_gallery_photo ]
  before_action :load_stock, only: %i[ show stock photos ]

  # All Tanks hasn't been redesigned yet
  layout "redesign", except: :index

  # GET /aquariums or /aquariums.json
  # Public tanks, plus the viewer's own private ones
  def index
    @aquariums = paginate(Aquarium.visible_to(helpers.current_user).includes(:user).order(created_at: :desc))
  end

  # GET /aquariums/1 — the tank page's Overview tab
  def show
  end

  # GET /aquariums/1/stock
  def stock
  end

  # GET /aquariums/1/photos
  def photos
  end

  # GET /aquariums/1/photo/card — the tank's photo, only for people who can see the tank
  def photo
    send_photo @aquarium.photo, params[:variant], Aquarium.photo_variants, public: @aquarium.public?
  end

  # GET /aquariums/1/gallery/5/thumb — one gallery photo (5 is its attachment id)
  def gallery_photo
    send_photo gallery_attachment, params[:variant], Aquarium.gallery_photos_variants, public: @aquarium.public?
  end

  # GET /aquariums/1/gallery/5 — a page showing the whole photo. The phone apps open
  # this, because they can only show pages, not a bare image like gallery_photo's.
  def show_gallery_photo
    @photo = gallery_attachment
  end

  # POST /aquariums/1/gallery — adds the uploaded photos (photos[]) to the gallery
  def add_gallery_photos
    files = Array(params[:photos]).compact_blank
    return redirect_to(photos_aquarium_path(@aquarium), alert: "Choose one or more photos to upload.") if files.empty?

    if @aquarium.gallery_photos.attach(files)
      redirect_to photos_aquarium_path(@aquarium), notice: "Added #{helpers.pluralize(files.size, 'photo')} to the gallery."
    else
      redirect_to photos_aquarium_path(@aquarium), alert: @aquarium.errors.full_messages.to_sentence
    end
  end

  # DELETE /aquariums/1/gallery/5
  def remove_gallery_photo
    gallery_attachment.purge_later
    redirect_to photos_aquarium_path(@aquarium), notice: "Photo removed from the gallery."
  end

  # PATCH /aquariums/1/gallery/5/feature — makes a gallery photo the tank's main
  # photo. It's copied, so deleting either one later doesn't affect the other.
  def feature_gallery_photo
    picked = gallery_attachment
    @aquarium.photo.attach(io: StringIO.new(picked.download), filename: picked.filename.to_s, content_type: picked.content_type)
    redirect_to photos_aquarium_path(@aquarium), notice: "Main photo updated."
  end

  # GET /aquariums/new
  # Starts from the user's preferences (default water type and privacy) and today's date
  def new
    @aquarium = Aquarium.new(
      water_type: Aquarium::WATER_TYPES.key(helpers.preferences.default_water),
      public: helpers.preferences.default_tank_public,
      set_up_on: Date.today,
    )
  end

  # GET /aquariums/1/edit
  def edit
  end

  # POST /aquariums or /aquariums.json
  def create
    @aquarium = helpers.current_user.aquariums.new(aquarium_params)

    respond_to do |format|
      if @aquarium.save
        format.html { redirect_to aquarium_url(@aquarium), notice: "Aquarium was successfully created." }
        format.json { render :show, status: :created, location: @aquarium }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @aquarium.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /aquariums/1 or /aquariums/1.json
  def update
    respond_to do |format|
      if @aquarium.update(aquarium_params)
        format.html { redirect_to aquarium_url(@aquarium), notice: "Aquarium was successfully updated." }
        format.json { render :show, status: :ok, location: @aquarium }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @aquarium.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /aquariums/1 or /aquariums/1.json
  def destroy
    @aquarium.destroy

    respond_to do |format|
      format.html { redirect_to aquariums_url, notice: "Aquarium was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  # Adds params[:count] of a species (the add form), or 1 when no count is sent (the + button).
  # list=plan adds to the tank's plan instead of its stock.
  # If that species is already on that list, its existing entry's count goes up instead of
  # creating a duplicate entry.
  def add_species
    # The official catalog or the owner's own custom species, never someone else's
    @species = Species.available_to(@aquarium.user).find(params[:species_id])
    count = (params[:count] || 1).to_i
    if count < 1
      return redirect_to stock_aquarium_path(@aquarium), alert: "You can only add 1 or more."
    end

    planning = params[:list] == "plan"
    entry = (planning ? @aquarium.planned_species : @aquarium.aquarium_species).find_or_initialize_by(species: @species)
    # (a new planned entry starts at 1, the column's default, so only a saved one counts)
    entry.count = (entry.persisted? ? entry.count.to_i : 0) + count

    if entry.save
      redirect_to stock_aquarium_path(@aquarium), notice: "Added #{count} #{@species.common_name}#{' to the plan' if planning}."
    else
      redirect_to stock_aquarium_path(@aquarium), alert: entry.errors.full_messages.to_sentence
    end
  end

  # Removes one, or deletes the whole entry when params[:all] is set.
  # Removing one stops at 0 and keeps the entry, so the tank remembers what to restock.
  def remove_species
    aquarium_species = @aquarium.aquarium_species.find(params[:aquarium_species_id])
    name = aquarium_species.species.common_name

    if params[:all].present?
      aquarium_species.destroy
      redirect_to stock_aquarium_path(@aquarium), notice: "Removed #{name} from this tank."
    elsif aquarium_species.count > 0
      aquarium_species.decrement!(:count)
      redirect_to stock_aquarium_path(@aquarium), notice: "Removed one #{name}."
    else
      redirect_to stock_aquarium_path(@aquarium), alert: "There are no #{name} left to remove."
    end
  end


  private
    # Use callbacks to share common setup or constraints between actions.
    def set_aquarium
      @aquarium = Aquarium.find(params[:id])
    end

    # What's in the tank, for the tabs' counts as well as their content.
    # @stock_by_category: [[category, [living entries sorted by name]], ...] in Species::CATEGORIES order.
    # @died_out: entries at 0, kept so the owner can restock. @planned: what's being considered.
    def load_stock
      living, @died_out = @aquarium.aquarium_species.includes(species: :user)
        .sort_by { |entry| helpers.species_name(entry.species).downcase }
        .partition { |entry| entry.count.positive? }
      @stock_by_category = living.group_by { |entry| entry.species.category }
        .sort_by { |category, _| Species::CATEGORIES.index(category) }
      # Living stock whose preferred water isn't the tank's
      @mismatched = living.reject { |entry| @aquarium.suits?(entry.species) }
      @outgrowing = living.select { |entry| @aquarium.outgrown_by?(entry.species) }
      @planned = @aquarium.planned_species.includes(species: :user).order(:created_at).to_a
      @stocking = Stocking.new(@aquarium, stocked: living, planned: @planned)
    end

    # Only allow a list of trusted parameters through.
    # The form takes the volume in the user's units; it's stored in gallons.
    def aquarium_params
      permitted = params.require(:aquarium).permit(:size, :water_type, :filter, :plants, :substrate, :public, :photo, :remove_photo,
        :name, :description, :set_up_year, :set_up_month, :set_up_day)
      permitted[:size] = Units.to_gallons(permitted[:size], helpers.preferences.units) if permitted.key?(:size)
      permitted
    end

    # A gallery photo of this tank, by attachment id (404 for any other)
    def gallery_attachment
      @aquarium.gallery_photos.find(params[:photo_id])
    end

    def require_visible
      unless @aquarium.visible_to?(helpers.current_user)
        redirect_to aquariums_path, alert: "That tank is private."
      end
    end

    def require_owner
      unless @aquarium.user == helpers.current_user
        redirect_to @aquarium, alert: "Only this tank's owner can perform this action."
      end
    end
end
