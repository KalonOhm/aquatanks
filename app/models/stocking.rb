# A rough guide to how full a tank is: the "inch of fish per gallon" rule, with
# the gallons depending on water type and adjusted for body size. Based on each
# species' adult size, never its current one. Explained to users in the FAQ
# (#stocking) and to us in DESIGN.md; keep all three in step.
class Stocking
  # Species#preferred_water value => gallons each inch of fish needs
  GALLONS_PER_INCH = { "freshwater" => 1, "brackish_water" => 3, "saltwater" => 5 }.freeze

  LIVE_PLANTS = 1.1
  FILTERS = { "Canister" => 1.1, "Wet/Dry (Trickle)" => 1.1, "Sponge" => 0.9 }.freeze

  # Small invertebrates make far less waste than a fish of the same length
  INVERTEBRATE = 0.2
  # A fish's waste grows with its body mass, not its length, so an inch of a long fish
  # counts for more than an inch of a short one: length × length ÷ 4. That equals the
  # plain inch rule at 4 inches. Fish under 2 inches count half their length.
  LENGTH_DIVISOR = 4
  SMALL_FISH = 2 # inches
  SMALL_FISH_FACTOR = 0.5

  # Percentages from which each band starts
  BANDS = { light: 0, moderate: 50, heavy: 80 }.freeze

  # One species' part of the load; planned says which list it's on
  Part = Struct.new(:species, :count, :percent, :planned, keyword_init: true)

  # stocked and planned: entries with a species and a count
  def initialize(aquarium, stocked:, planned: [])
    @aquarium = aquarium
    @stocked = stocked.select { |entry| entry.count.positive? }
    @planned = planned
  end

  # Inches of fish the tank can hold; nil without a volume and water type
  def capacity
    gallons_per_inch = GALLONS_PER_INCH[@aquarium.species_water]
    return unless gallons_per_inch && @aquarium.size&.positive?

    @aquarium.size.to_f / gallons_per_inch * (@aquarium.plants ? LIVE_PLANTS : 1) * FILTERS.fetch(@aquarium.filter, 1)
  end

  def known?
    capacity.present?
  end

  def percent = exact_percent.round
  def percent_with_plan = exact_percent(with_plan: true).round

  # Before rounding, for adding to
  def exact_percent(with_plan: false)
    parts.select { |part| with_plan || !part.planned }.sum(&:percent)
  end

  # What one more of a species would add; nil when that can't be worked out
  def percent_each(species)
    self.class.load_of(species) / capacity * 100 if known? && (species.category == "plant" || species.adult_length_cm)
  end

  def band(percent = self.percent)
    percent > 100 ? :overstocked : BANDS.select { |_, from| percent >= from }.keys.last
  end

  # What makes up the load, largest first
  def parts
    @parts ||= known? ? (parts_of(@stocked, false) + parts_of(@planned, true)).sort_by { |part| -part.percent } : []
  end

  # Animals without a usable size, which the meter has to leave out
  def unmeasured
    (@stocked + @planned).map(&:species).uniq.select { |species| species.category != "plant" && species.adult_length_cm.nil? }
  end

  # The inches one animal counts as
  def self.load_of(species)
    return 0 if species.category == "plant" || species.adult_length_cm.nil?

    inches = species.adult_length_cm.to_f / Units::CM_PER_INCH
    return inches * INVERTEBRATE if species.category == "invertebrate"

    inches < SMALL_FISH ? inches * SMALL_FISH_FACTOR : inches * inches / LENGTH_DIVISOR
  end

  private

  def parts_of(entries, planned)
    entries.filter_map do |entry|
      load = self.class.load_of(entry.species) * entry.count
      Part.new(species: entry.species, count: entry.count, percent: load / capacity * 100, planned:) if load.positive?
    end
  end
end
