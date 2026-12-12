class PagesController < ApplicationController
  # The species pictured on each "browse by category" tile. Any that's missing
  # (an unseeded database, or renamed on Wikipedia) gets its category's drawing.
  CATEGORY_FACES = {
    "fish" => "Paracheirodon axelrodi",
    "invertebrate" => "Lysmata amboinensis",
    "plant" => "Rotala rotundifolia",
    "amphibian" => "Ambystoma mexicanum",
  }.freeze

  # GET / — what the site is for guests, your tanks when signed in, and ways
  # into the catalog and other people's tanks for both. The full dashboard
  # planned in DESIGN.md needs the logbook first.
  def home
    viewer = helpers.current_user
    @my_tanks = viewer.aquariums.for_cards.order(created_at: :desc).limit(4) if viewer
    # Newest public tanks by other people, the ones with a photo first
    @public_tanks = Aquarium.where(public: true).where.not(user_id: viewer&.id).for_cards.left_joins(:photo_attachment)
      .order(Arel.sql("active_storage_attachments.id IS NULL"), created_at: :desc).limit(4)

    @species_counts = Species.official.group(:category).count
    faces = Species.official.where(taxonomic_name: CATEGORY_FACES.values).index_by(&:category)
    @category_faces = CATEGORY_FACES.keys.index_with { |category| faces[category] || Species.new(category:) }
  end

  # GET /faq — static questions and answers (app/views/pages/faq.html.erb)
  def faq
  end
end
