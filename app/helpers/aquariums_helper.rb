module AquariumsHelper
  PLACEHOLDER_TANK_IMAGE = "https://img.clipartlook.com/easy-free-clipart-aquarium-clipart-191_165.gif".freeze

  # The tank's uploaded photo at a pre-sized variant (:card or :large, see
  # Aquarium), or the clipart when there isn't one.
  def tank_photo_tag(aquarium, variant: :card, **options)
    alt = aquarium.display_name
    if aquarium.photo.attached? && aquarium.photo.blob.persisted?
      # v= changes with each upload, so a cached old photo is never shown
      image_tag photo_aquarium_path(aquarium, variant, v: aquarium.photo.blob.id), alt: alt, **options
    else
      image_tag PLACEHOLDER_TANK_IMAGE, alt: alt, **options
    end
  end
  # The tank's photo, or rippling water in its water type's colour (redesigned pages)
  def tank_picture(aquarium, variant: :card, wide: false, **options)
    return tank_placeholder(aquarium.species_water, wide:, **options) unless tank_photo?(aquarium)

    options[:class] = [options[:class], "object-cover"]
    tank_photo_tag(aquarium, variant:, **options)
  end

  # Whether there's a saved photo (a rejected upload is attached but not saved)
  def tank_photo?(aquarium)
    aquarium.photo.attached? && aquarium.photo.blob.persisted?
  end

  # "Set up March 2025", as precisely as the owner knows it; nil when they don't
  def setup_date(aquarium)
    return unless aquarium.set_up_on

    format = { "year" => "%Y", "month" => "%B %Y" }.fetch(aquarium.set_up_precision, "%B %-d, %Y")
    "Set up #{aquarium.set_up_on.strftime(format)}"
  end

  # link_to arguments that open a whole (uncropped) gallery photo: in a new tab, or on
  # its own page in the phone apps, which can't show a bare image
  def gallery_photo_link(aquarium, photo)
    return [show_gallery_photo_aquarium_path(aquarium, photo.id)] if hotwire_native_app?

    [gallery_photo_aquarium_path(aquarium, photo.id, :full), { target: "_blank", rel: "noopener" }]
  end

  # "4 species, 28 animals" for one group on the Stock tab
  def stock_total(category, entries)
    noun = category == "plant" ? "plant" : "animal"
    "#{entries.size} species, #{pluralize(entries.sum(&:count), noun)}"
  end

  # Attributes for links between the tank page's tabs. On the website only the
  # part below the header is swapped, which keeps the scroll position. The phone
  # apps replace the whole screen, so Back leaves the tank.
  def tank_tab_data
    hotwire_native_app? ? { turbo_action: "replace" } : { turbo_frame: "tank_tab", turbo_action: "advance" }
  end
end
