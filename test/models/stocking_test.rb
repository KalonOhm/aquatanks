require "test_helper"

class StockingModelTest < ActiveSupport::TestCase
  Entry = Struct.new(:species, :count)

  def fish(inches, category: "fish", **) = Species.new(common_name: "x", category:, adult_length_cm: inches && inches * 2.54, **)
  def tank(**) = Aquarium.new(size: 20, water_type: "Freshwater", **)
  def percent(tank, *entries, planned: []) = Stocking.new(tank, stocked: entries.map { Entry.new(*_1) }, planned: planned.map { Entry.new(*_1) })

  test "an animal's load depends on its adult size and kind" do
    { fish(1) => 0.5, fish(2) => 1, fish(4) => 4, fish(10) => 25, fish(nil) => 0,
      fish(10, category: "invertebrate") => 2, fish(4, category: "amphibian") => 4, fish(10, category: "plant") => 0 }
      .each { |species, load| assert_in_delta load, Stocking.load_of(species), 0.05 } # lengths are kept to 0.1 cm
  end

  test "capacity depends on water, plants and filter" do
    assert_in_delta 20, percent(tank).capacity
    assert_in_delta 20 / 3.0, percent(tank(water_type: "Brackish Water")).capacity
    assert_in_delta 4, percent(tank(water_type: "Saltwater")).capacity
    assert_in_delta 20 * 1.1 * 1.1, percent(tank(plants: true, filter: "Canister")).capacity
    assert_in_delta 18, percent(tank(plants: false, filter: "Sponge")).capacity
  end

  test "stock and plan add up, died-out species don't count" do
    stocking = percent(tank(size: 100), [fish(10), 1], [fish(10), 0], planned: [[fish(10), 2]])
    assert_equal [25, 75], [stocking.percent, stocking.percent_with_plan]
    assert_equal [true, false], stocking.parts.map(&:planned)
  end

  test "bands" do
    { 0 => :light, 49 => :light, 50 => :moderate, 79 => :moderate, 80 => :heavy, 100 => :heavy, 101 => :overstocked }
      .each { |percent, band| assert_equal band, percent(tank).band(percent) }
  end

  test "typical tanks land where fishkeepers would put them" do
    planted = tank(plants: true, filter: "Power (Hang-on-Back)")
    assert_equal :moderate, percent(planted, [fish(1.5), 10], [fish(2), 6], [fish(2.2), 1]).band
    assert_equal :overstocked, percent(planted, [fish(1.5), 20], [fish(2), 10], [fish(2.4), 6]).band
    assert_equal :overstocked, percent(tank(size: 10), [fish(6), 2]).band # two goldfish
  end

  test "unknown without a volume or water type, and unsized animals are named" do
    assert_not percent(tank(size: nil), [fish(2), 1]).known?
    assert_not percent(tank(water_type: nil), [fish(2), 1]).known?
    assert_equal [], percent(tank(size: 0), [fish(2), 1]).parts
    unsized = fish(nil)
    assert_equal [unsized], percent(tank, [unsized, 1], [fish(nil, category: "plant"), 1]).unmeasured
  end

  test "a species outgrows a tank by its own minimum, or else by its length" do
    assert_not tank.outgrown_by?(fish(8))  # 20 gallons is about 26 inches long
    assert tank.outgrown_by?(fish(9))
    assert tank.outgrown_by?(fish(3, min_tank_gallons: 30))
    assert_not tank.outgrown_by?(fish(20, min_tank_gallons: 20))
    assert_not tank.outgrown_by?(fish(30, category: "plant"))
    assert_not tank.outgrown_by?(fish(nil))
    assert_not tank(size: nil).outgrown_by?(fish(30))
  end

  test "adult length follows the size text" do
    species = Species.create!(common_name: "x", size: "15 cm (5.9 in) fem / 10 cm (3.9 in) male")
    assert_equal 15, species.adult_length_cm
    species.update!(size: '4"')
    assert_in_delta 10.2, species.adult_length_cm
    species.update!(size: "big")
    assert_nil species.adult_length_cm
  end
end
