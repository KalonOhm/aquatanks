require "test_helper"

# The tank page's header and the form behind it
class TankPageTest < ActionDispatch::IntegrationTest
  setup { @user = sign_in_new_user }

  test "a new tank's name, description and setup date show on its page" do
    get new_aquarium_url
    assert_select "input[name='aquarium[set_up_year]'][value='#{Date.today.year}']"

    post aquariums_url, params: { aquarium: { name: "Living room reef", description: "Mostly <soft> corals", size: 75, water_type: "Saltwater",
      plants: "false", set_up_year: "2025", set_up_month: "3", set_up_day: "" } }
    follow_redirect!
    assert_select "h1", "Living room reef"
    assert_select "main p", "Mostly <soft> corals"
    assert_select "span", "Set up March 2025"
    assert_select "title", "Living room reef · Aquatanks"

    get aquariums_url
    assert_select "#aquariums h2 a", "Living room reef"
  end

  test "a tank from before these existed still works" do
    tank = @user.aquariums.create!
    [aquarium_url(tank), stock_aquarium_url(tank), photos_aquarium_url(tank), edit_aquarium_url(tank)].each do |url|
      get url
      assert_response :success
    end
    get aquarium_url(tank)
    assert_select "h1", "tankowner's aquarium"
    assert_no_match "Set up", response.body
  end

  test "a bad setup date is explained, keeping what was typed" do
    tank = @user.aquariums.create!(size: 10, water_type: "Freshwater")
    patch aquarium_url(tank), params: { aquarium: { set_up_year: "2025", set_up_month: "2", set_up_day: "30" } }
    assert_response :unprocessable_entity
    assert_select "[role=alert]", /Setup date isn't a real date/
    assert_select "input[name='aquarium[set_up_day]'][value='30'][aria-invalid=true]"
  end

  test "each tab is marked as current" do
    tank = @user.aquariums.create!(size: 10, water_type: "Freshwater")
    { aquarium_url(tank) => "Overview", stock_aquarium_url(tank) => "Stock", photos_aquarium_url(tank) => "Photos" }.each do |url, label|
      get url
      assert_select ".tab[aria-current=page]", /#{label}/
    end
  end
end
