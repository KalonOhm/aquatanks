module SpeciesHelper
  # Where a species' facts come from, or whose it is
  def species_source(species)
    return "Custom species, added by #{species.user.name}." unless species.official?

    article = "https://en.wikipedia.org/w/index.php?#{{ search: species.taxonomic_name.presence || species.common_name }.to_query}"
    safe_join(["From Wikipedia's aquarium species lists. ", link_to("Look it up on Wikipedia", article, class: "link"),
      " or ", link_to("report a mistake", faq_path, class: "link"), "."])
  end

  # Wikipedia's pictures come in fixed widths, and the catalog stores a small one.
  WIKIPEDIA_WIDTH = %r{(?<=/)\d+px-(?=[^/]+\z)}

  # A species' picture. width: 250 or 500 asks Wikipedia for that size. If it has none, the stored
  # picture is tried, and after that (or without a picture at all) a drawing of its category is shown.
  # The swaps use inline JS, so they would need allowing if a Content Security Policy is ever turned on.
  def species_image_tag(species, width: nil, **options)
    drawing = image_path("species-#{species.category}.svg")
    stored = species.image_url.presence
    src = width && stored ? stored.sub(WIKIPEDIA_WIDTH, "#{width}px-") : stored
    options[:data] = { stored: }.merge(options[:data] || {}) if src != stored
    image_tag src || drawing,
      alt: species_name(species),
      onerror: "if(this.dataset.stored){this.src=this.dataset.stored;delete this.dataset.stored}else{this.onerror=null;this.src='#{drawing}'}",
      **options
  end

  # Address of the catalog with one filter changed. It always says which water, because
  # leaving that out means the viewer's default.
  def catalog_path(**changes)
    filters = { q: params[:q], category: params[:category], fits: params[:fits], favourites: params[:favourites], per_page: params[:per_page], **changes }.compact_blank
    species_index_path(**filters, water: changes.fetch(:water, @water).to_s)
  end

  # One on/off filter above the catalog. In the phone apps it changes the screen instead of adding one to go back through.
  def filter_chip(label, icon_name, on:, path:)
    link_to path, class: "chip", aria: { current: ("true" if on) }, data: (hotwire_native_app? ? { turbo_action: "replace" } : {}) do
      safe_join([icon(icon_name, size: "h-4 w-4"), label, (icon(:x, size: "h-3.5 w-3.5") if on)])
    end
  end

  # "617 saltwater fish that fit your tanks, matching “tang”"
  def catalog_summary(total)
    noun = params[:category].in?(Species::CATEGORIES) ? (total == 1 ? params[:category] : CATEGORY_HEADINGS[params[:category]].downcase) : "species"
    text = [number_with_delimiter(total), DesignHelper::WATER_STYLES.dig(@water, 0)&.downcase, noun].compact.join(" ")
    text += total == 1 ? " that fits your tanks" : " that fit your tanks" if @tanks.any? && params[:fits].present?
    text += " in your favourites" if logged_in? && params[:favourites].present?
    text += ", matching “#{params[:q]}”" if params[:q].present?
    text
  end

  # On a link to species#add: opens it in the page's dialog (shared/_add_sheet), or as a screen in the phone apps
  def add_sheet_data
    hotwire_native_app? ? {} : { turbo_frame: "add_to_tank" }
  end

  CATEGORY_ICONS = { "fish" => :fish, "invertebrate" => :snail, "plant" => :plant, "amphibian" => :frog }.freeze

  CATEGORY_HEADINGS = {
    "fish" => "Fish",
    "invertebrate" => "Invertebrates",
    "plant" => "Plants",
    "amphibian" => "Amphibians",
  }.freeze

  # Whether to lead with the scientific name (the "scientific names first"
  # preference, when the species has one)
  def scientific_first?(species)
    preferences.scientific_names_first && species.taxonomic_name.present?
  end

  # The name to show first
  def species_name(species)
    scientific_first?(species) ? species.taxonomic_name : species.common_name
  end

  # The other name, or nil when there isn't a different one
  def species_other_name(species)
    other = scientific_first?(species) ? species.common_name : species.taxonomic_name
    other unless other.blank? || other == species_name(species)
  end

  # "Freshwater plant", "Saltwater invertebrate", ...
  def species_kind(species)
    [species.preferred_water&.sub("_water", ""), species.category].compact_blank.join(" ").capitalize
  end
end
