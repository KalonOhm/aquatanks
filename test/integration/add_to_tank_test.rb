require "test_helper"

# "Add to a tank" from the catalog and a species' page
class AddToTankTest < ActionDispatch::IntegrationTest
  setup do
    @species = species(:one)
    @species.update!(size: "10 cm") # counts as about 3.9 inches
  end

  test "guests aren't offered it" do
    get species_index_url
    assert_select "#species a[href*='/add']", 0
    get add_species_url(@species)
    assert_redirected_to login_url
    assert_no_difference("AquariumSpecies.count") { post add_species_url(@species), params: { aquarium_id: aquaria(:one).id, count: 1 } }
  end

  test "someone without a tank is sent to make one" do
    sign_in_new_user
    get add_species_url(@species)
    assert_select "turbo-frame a[href='#{new_aquarium_path}']"
    assert_select "form.flex", 0
  end

  test "tanks are listed with what adding would do, the best fit first" do
    user = sign_in_new_user
    user.aquariums.create!(name: "Bowl", size: 2, water_type: "Freshwater")
    user.aquariums.create!(name: "A reef", size: 75, water_type: "Saltwater")
    fits = user.aquariums.create!(name: "Community", size: 20, water_type: "Freshwater")
    fits.add_species(@species, count: 2)
    @species.update!(size: "8 cm", min_tank_gallons: 1) # so the bowl is only too full, not too small
    get add_species_url(@species, return_to: "/species?q=black")
    assert_equal ["Community", "Bowl", "A reef"], css_select(".choice .font-medium").map(&:text)
    assert_select "input[type=radio][value='#{fits.id}'][checked]"
    assert_select ".choice:first-child", /20 gallons, 2 in it.*Stocking 25% → 37%/m
    assert_select ".choice:last-child .text-warning", /Prefers freshwater/
    assert_select "input[name=return_to][value='/species?q=black']"
  end

  test "no tank is picked for you when none suits the species" do
    sign_in_new_user.aquariums.create!(size: 75, water_type: "Saltwater")
    get add_species_url(@species)
    assert_select ".choice input:not([checked])", 1
  end

  test "adding to the stock or plan goes back where you were" do
    user = sign_in_new_user
    tank = user.aquariums.create!(name: "Community", size: 20, water_type: "Freshwater")
    2.times { post add_species_url(@species), params: { aquarium_id: tank.id, count: 3, list: "stock", return_to: "/species?page=2" } }
    assert_redirected_to "/species?page=2"
    assert_equal "Added 3 Black tetra to Community.", flash[:notice]
    post add_species_url(@species), params: { aquarium_id: tank.id, count: 4, list: "plan" }
    assert_redirected_to species_url(@species)
    assert_equal "Added 4 Black tetra to the plan for Community.", flash[:notice]
    assert_equal [[6], [4]], [tank.aquarium_species.pluck(:count), tank.planned_species.pluck(:count)]
  end

  test "it won't send you to another site, or add none" do
    tank = sign_in_new_user.aquariums.create!(size: 20, water_type: "Freshwater")
    ["https://evil.example/", "//evil.example/"].each do |elsewhere|
      post add_species_url(@species), params: { aquarium_id: tank.id, count: 0, return_to: elsewhere }
      assert_redirected_to species_url(@species)
      assert_equal "You can only add 1 or more.", flash[:alert]
    end
    assert_empty tank.species
  end

  test "only your own tanks, and never someone else's custom species" do
    other = User.create!(name: "otherowner", email: "other@ex.com", password: "secret123")
    theirs = other.aquariums.create!(size: 20, water_type: "Freshwater")
    custom = other.custom_species.create!(common_name: "Homebred guppy", category: "fish")
    theirs.add_species(custom)
    mine = sign_in_new_user.aquariums.create!(size: 20, water_type: "Freshwater")

    post add_species_url(@species), params: { aquarium_id: theirs.id, count: 1 }
    assert_response :not_found
    post add_species_url(custom), params: { aquarium_id: mine.id, count: 1 }
    assert_response :not_found
    get species_url(custom)
    assert_select "a[href*='/add']", 0
  end

  test "in the phone apps it's a screen of its own, and filters change the screen in place" do
    sign_in_new_user
    native = { "User-Agent" => "Hotwire Native Android; Turbo Native Android" }
    get species_index_url, headers: native
    assert_select "#species a[href*='/add']:not([data-turbo-frame])", 3
    assert_select ".chip[data-turbo-action=replace]", 8
  end
end
