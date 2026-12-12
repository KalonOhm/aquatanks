require "application_system_test_case"

# The Stock tab's menus, counts and floating messages in a real browser
class StockTest < ApplicationSystemTestCase
  setup do
    user = User.create!(name: "tankowner", email: "owner@ex.com", password: "secret123")
    @tank = user.aquariums.create!(size: 20, water_type: "Freshwater")
    @tank.aquarium_species.create!(species: species(:one), count: 2)
    visit login_url
    fill_in "Email", with: user.email
    fill_in "Password", with: "secret123"
    click_button "Log in"
    assert_text "Login successful"
  end

  test "switching tabs changes the address and Back returns" do
    visit aquarium_url(@tank)
    within(".tabs") { click_on "Stock" }
    assert_current_path stock_aquarium_path(@tank)
    assert_selector ".stepper output", text: "2"
    page.go_back
    assert_current_path aquarium_path(@tank)
    assert_selector "h2", text: "What lives here"
  end

  test "planning a species, then moving it to the stock" do
    visit stock_aquarium_url(@tank)
    find("#list_plan", visible: :all).click # see-through, over its label
    fill_in "Add a species", with: "java"
    click_on "Java fern"
    click_button "Add"
    within("#plan") do
      assert_text "Java fern"
      click_button "Plan one more Java fern"
      assert_selector "output", text: "2"
      find("summary[aria-label='More actions for planned Java fern']").click
      fill_in "Note", with: "For the back corner"
      click_button "Save note"
      assert_text "For the back corner"
      click_button "Move Java fern to stock"
    end
    assert_no_selector "#plan"
    assert_selector "h2", text: "Plants"
    assert_equal 2, @tank.aquarium_species.find_by(species: species(:two)).count
  end

  test "changing the count and removing a species" do
    visit stock_aquarium_url(@tank)
    name = species(:one).common_name
    click_button "Add one #{name}"
    assert_selector ".stepper output", text: "3"
    assert_selector ".toast", text: "Added 1 #{name}"
    find(".toast button").click
    assert_no_selector ".toast"

    find("summary[aria-label='More actions for #{name}']").click
    click_button "Remove from list"
    within("dialog") { click_button "Remove" }
    assert_text "Nothing stocked yet"
    assert_equal 0, @tank.aquarium_species.count
  end
end
