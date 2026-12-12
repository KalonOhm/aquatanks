require "application_system_test_case"

class DeleteTankTest < ApplicationSystemTestCase
  test "deleting a tank asks you to type delete, and cancelling keeps it" do
    user = User.create!(name: "tankowner", email: "owner@ex.com", password: "secret123")
    tank = user.aquariums.create!(size: 10, water_type: "Freshwater")
    visit login_url
    fill_in "Email", with: user.email
    fill_in "Password", with: "secret123"
    click_button "Log in"
    assert_text "Login successful"

    visit aquarium_url(tank)
    open_delete_dialog
    within("dialog") { click_button "Cancel" }
    assert_no_selector "dialog[open]"
    assert_current_path aquarium_path(tank)
    assert Aquarium.exists?(tank.id)

    open_delete_dialog
    within("dialog") do
      assert_button "Delete tank", disabled: true
      fill_in "Type delete to confirm", with: "delet"
      find_field("Type delete to confirm").send_keys(:enter) # not enough, and Enter doesn't cancel
      assert_button "Delete tank", disabled: true
      fill_in "Type delete to confirm", with: "Delete"
      click_button "Delete tank"
    end
    assert_text "Aquarium was successfully destroyed."
    assert_not Aquarium.exists?(tank.id)
  end

  private

  def open_delete_dialog
    find("summary[aria-label='More actions for this tank']").click
    click_button "Delete tank"
    assert_selector "dialog[open]", text: "Delete this tank"
  end
end
