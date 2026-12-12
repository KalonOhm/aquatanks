module StockingHelper
  # Band => [label, badge class, meter colour]
  STOCKING_BANDS = {
    light: ["Light", "badge-success", "bg-primary"],
    moderate: ["Moderate", "badge-success", "bg-primary"],
    heavy: ["Heavy", "badge-warning", "bg-warning"],
    overstocked: ["Overstocked", "badge-danger", "bg-danger"],
  }.freeze

  def stocking_badge(band)
    label, badge_class = STOCKING_BANDS.fetch(band)
    tag.span label, class: ["badge", badge_class]
  end

  # The bar: stock solid, the plan striped after it. Past 100% it's simply full.
  def stocking_meter(stocking)
    stock = [stocking.percent, 100].min
    plan = [stocking.percent_with_plan, 100].min - stock
    label = "#{stocking.percent}% stocked"
    label += ", #{stocking.percent_with_plan}% with the plan" if stocking.percent_with_plan > stocking.percent
    tag.div class: "meter", role: "img", aria: { label: } do
      safe_join [
        tag.div(class: STOCKING_BANDS.fetch(stocking.band).last, style: "width: #{stock}%"),
        tag.div(class: "meter-planned", style: "width: #{plan}%"),
      ]
    end
  end

  # What's wrong with keeping this species in this tank, as sentences
  def species_warnings(aquarium, species)
    warnings = []
    unless aquarium.suits?(species)
      warnings << "Prefers #{species.preferred_water.humanize.downcase}; this is a #{aquarium.water_type.downcase} tank."
    end
    if aquarium.outgrown_by?(species)
      warnings << if species.min_tank_gallons
        "Needs at least #{volume_text(species.min_tank_gallons)}; this tank is #{tank_volume(aquarium)}."
      else
        "Grows to about #{length_text(species.adult_length_cm)}, likely too big for this tank."
      end
    end
    warnings
  end
end
