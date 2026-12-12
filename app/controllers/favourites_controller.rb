class FavouritesController < ApplicationController
  before_action :require_user

  TABS = { "species" => Species, "tanks" => Aquarium, "people" => User }.freeze

  # GET /favourites — ?show=tanks or people for the other tabs
  def index
    user = helpers.current_user
    @tab = params[:show].presence_in(TABS.keys) || "species"
    @counts = TABS.transform_values { |model| model.favourites_of(user).count }

    list = TABS[@tab].favourites_of(user)
    list = list.for_cards if @tab == "tanks"
    list = list.preload(avatar_attachment: :blob) if @tab == "people"
    @favourites = paginate(list)
    @tank_counts = Aquarium.where(user: @favourites, public: true).group(:user_id).count if @tab == "people"
  end

  # POST /favourites — type (a Favourite::ALLOWED key) and id of what to star
  def create
    allowed = Favourite::ALLOWED[params[:type]] or return head(:not_found)
    record = allowed.call(helpers.current_user).find(params[:id])
    helpers.current_user.favourites.find_or_create_by!(favouritable: record)
    show_button record
  end

  # DELETE /favourites — the same type and id
  def destroy
    favourite = helpers.current_user.favourites.find_by(favouritable_type: params[:type], favouritable_id: params[:id])
    return redirect_back_or_to(favourites_path) unless favourite

    favourite.destroy
    show_button favourite.favouritable
  end

  private
    # Swaps just the button, so starring something in a list doesn't move the page
    def show_button(record)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(helpers.dom_id(record, :favourite),
            partial: "favourites/button", locals: { record:, large: params[:large].present? })
        end
        format.html { redirect_back_or_to favourites_path }
      end
    end
end
