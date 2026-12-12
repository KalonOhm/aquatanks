require "test_helper"

# The tank page: adding species and how the stocked list is shown
class StockingTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(name: "tankowner", email: "owner@example.com", password: "secret123")
    @tank = @user.aquariums.create!(size: 20, water_type: "Freshwater")
    post login_url, params: { email: @user.email, password: "secret123" }
  end

  test "stocked species are grouped by category" do
    post add_species_aquarium_url(@tank), params: { species_id: species(:two).id, count: 3 }
    post add_species_aquarium_url(@tank), params: { species_id: species(:one).id }

    assert_redirected_to stock_aquarium_url(@tank)
    follow_redirect!
    assert_equal ["Stocking", "Fish", "Plants"], css_select("h2").map(&:text)
    assert_select "section", /Plants\s+1 species, 3 plants/
    assert_select ".stepper output", "3"

    get aquarium_url(@tank)
    assert_select "#stock-summary dt", /Plants\s*1 species, 3 plants/
  end

  test "the add form searches with the tank's water type" do
    get stock_aquarium_url(@tank)
    assert_select "[data-controller='species-search'][data-species-search-water-value='freshwater']"
    assert_select "input[type=submit][value='Add'][disabled]"
  end

  test "a species at zero moves to Died out, and can be restocked" do
    entry = @tank.aquarium_species.create!(species: species(:two), count: 1)
    delete remove_species_aquarium_url(@tank), params: { aquarium_species_id: entry.id }
    follow_redirect!
    assert_select "#died-out .row", 1
    assert_select ".stepper", 0

    post add_species_aquarium_url(@tank), params: { species_id: species(:two).id }
    follow_redirect!
    assert_select "#died-out", 0
    assert_select ".stepper output", "1"
  end

  test "visitors see the stock without any controls" do
    @tank.aquarium_species.create!(species: species(:one), count: 4)
    @tank.aquarium_species.create!(species: species(:two), count: 0)
    delete logout_url
    get stock_aquarium_url(@tank)
    assert_select "#tank_tab .row", 2
    assert_select "#tank_tab form", 0
    get aquarium_url(@tank)
    assert_select "a[href=?]", edit_aquarium_path(@tank), count: 0
    assert_select "main form", 0
  end

  test "stock that doesn't suit the tank's water is flagged" do
    saltwater = species(:three)
    @tank.aquarium_species.create!(species: saltwater, count: 2)
    @tank.aquarium_species.create!(species: species(:one), count: 1)

    get aquarium_url(@tank)
    assert_match "1 stocked species prefers different water", response.body
    get stock_aquarium_url(@tank)
    assert_match "1 stocked species prefers different water", response.body
    assert_match "Prefers saltwater; this is a freshwater tank.", response.body
    assert_select "p", text: /Prefers freshwater/, count: 0
  end

  test "no warning when everything suits, or the mismatch has died out" do
    @tank.aquarium_species.create!(species: species(:three), count: 0)
    get aquarium_url(@tank)
    assert_no_match "prefers different water", response.body
  end
end
