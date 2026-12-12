require "application_system_test_case"

# The "add to a tank" dialog (sheet_controller.js, add_to_tank_controller.js)
class AddToTankTest < ApplicationSystemTestCase
  test "adding from the catalog, staying on the same page" do
    species(:one).update!(size: "10 cm")
    user = User.create!(name: "tankowner", email: "owner@ex.com", password: "secret123")
    user.aquariums.create!(name: "A reef", size: 75, water_type: "Saltwater")
    tank = user.aquariums.create!(name: "Community", size: 20, water_type: "Freshwater")
    visit login_url
    fill_in "Email", with: user.email
    fill_in "Password", with: "secret123"
    click_button "Log in"
    assert_text "Login successful"

    visit species_index_url(q: "black")
    click_link "Add Black tetra to a tank"
    within "dialog[open]" do
      assert_text "Stocking 0% → 19%"
      2.times { click_button "One more" }
      assert_text "Stocking 0% → 58%"
      click_button "Close"
    end
    assert_no_selector "dialog[open]"

    click_link "Add Black tetra to a tank"
    within "dialog[open]" do
      find("#add_list_plan", visible: :all).click
      fill_in "How many", with: 4
      assert_text "With the plan 0% → 78%"
      click_button "Add"
    end
    assert_text "Added 4 Black tetra to the plan for Community."
    assert_no_selector "dialog[open]"
    assert_current_path species_index_path(q: "black")
    assert_equal [4], tank.planned_species.pluck(:count)

    # and it still opens after the page has updated in place
    click_link "Add Black tetra to a tank"
    assert_selector "dialog[open]", text: "4 planned"
    find("body").send_keys :escape
    assert_no_selector "dialog[open]"
  end
end
