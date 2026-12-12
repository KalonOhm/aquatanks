require "test_helper"

# Planned stock, and the stocking meter and size warnings on the tank page
class PlanTest < ActionDispatch::IntegrationTest
  setup do
    @user = sign_in_new_user
    @tank = @user.aquariums.create!(size: 20, water_type: "Freshwater")
    @tetra = species(:one)
    @tetra.update!(size: "10 cm (3.9 in)")
  end

  def plan(species = @tetra, count: 2) = @tank.planned_species.create!(species:, count:)

  test "adding to the plan leaves the stock alone, and adds up" do
    2.times { post add_species_aquarium_url(@tank), params: { species_id: @tetra.id, count: 2, list: "plan" } }
    assert_redirected_to stock_aquarium_url(@tank)
    assert_equal [4], @tank.planned_species.pluck(:count)
    assert_equal 0, @tank.aquarium_species.count

    follow_redirect!
    assert_select "#plan .row-planned", 1
    assert_select "#stocking", /0% now,\s+78% with the plan/
  end

  test "moving to the stock joins what's already there" do
    @tank.aquarium_species.create!(species: @tetra, count: 3)
    post stock_aquarium_planned_species_url(@tank, plan)
    assert_equal [5], @tank.aquarium_species.pluck(:count)
    assert_equal 0, @tank.planned_species.count
  end

  test "changing the count and note, and taking it off" do
    entry = plan
    patch aquarium_planned_species_url(@tank, entry), params: { planned_species: { note: "After <the> plants" } }
    follow_redirect!
    assert_select "#plan p", "After <the> plants"
    patch aquarium_planned_species_url(@tank, entry), params: { planned_species: { count: 0 } }
    assert_match "greater than 0", flash[:alert]
    assert_equal 2, entry.reload.count
    delete aquarium_planned_species_url(@tank, entry)
    assert_not PlannedSpecies.exists?(entry.id)
  end

  test "nobody else can change a plan, but they see a public tank's" do
    entry = plan
    delete logout_url
    delete aquarium_planned_species_url(@tank, entry)
    assert_redirected_to login_url

    sign_in_new_user(name: "stranger")
    patch aquarium_planned_species_url(@tank, entry), params: { planned_species: { count: 9 } }
    assert_response :not_found
    post stock_aquarium_planned_species_url(@tank, entry)
    assert_response :not_found
    delete aquarium_planned_species_url(@tank, entry)
    assert_response :not_found
    assert_equal 2, entry.reload.count

    get stock_aquarium_url(@tank)
    assert_select "#plan .row-planned", 1
    assert_select "#tank_tab form", 0
  end

  test "a custom species in a public plan can be opened by visitors" do
    custom = @user.custom_species.create!(common_name: "Moss ball", category: "plant")
    plan(custom)
    delete logout_url
    get species_url(custom)
    assert_response :success
    @tank.update!(public: false)
    get species_url(custom)
    assert_redirected_to species_index_url
  end

  test "deleting a tank or species takes its plans with it" do
    custom = @user.custom_species.create!(common_name: "Moss ball", category: "plant")
    plan
    plan(custom)
    custom.destroy!
    assert_equal 1, PlannedSpecies.count
    @tank.destroy!
    assert_equal 0, PlannedSpecies.count
  end

  test "the meter and a size warning show on the tank page, in the viewer's units" do
    big = Species.create!(common_name: "Oscar", size: "45 cm (18 in)", preferred_water: "freshwater")
    @tank.aquarium_species.create!(species: big, count: 1)
    get aquarium_url(@tank)
    assert_select "#stocking .badge", "Overstocked"
    assert_select "#stocking dt", "1 Oscar"
    assert_select ".stat dd", /Overstocked, \d+%/
    assert_select ".alert", /1 stocked species will likely outgrow this tank: Oscar/

    get stock_aquarium_url(@tank)
    assert_match "Grows to about 18 in, likely too big for this tank.", response.body
    @user.update!(units: "metric")
    get stock_aquarium_url(@tank)
    assert_match "Grows to about 45 cm, likely too big for this tank.", response.body
    big.update!(min_tank_gallons: 75)
    get stock_aquarium_url(@tank)
    assert_match "Needs at least 283.9 L; this tank is 75.7 L.", response.body
  end

  test "without a volume the owner is asked for it and visitors see nothing" do
    @tank.update!(size: nil)
    @tank.aquarium_species.create!(species: @tetra, count: 1)
    get aquarium_url(@tank)
    assert_match "Add the tank&#39;s volume and water type", response.body.gsub("tank's volume", "tank&#39;s volume")
    delete logout_url
    get aquarium_url(@tank)
    assert_no_match "volume and water type", response.body
    assert_select "#stocking", 0
  end
end
