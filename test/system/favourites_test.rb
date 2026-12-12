require "application_system_test_case"

class FavouritesTest < ApplicationSystemTestCase
  setup do
    User.create!(name: "tankowner", email: "owner@ex.com", password: "secret123")
    visit login_url
    fill_in "Email", with: "owner@ex.com"
    fill_in "Password", with: "secret123"
    click_button "Log in"
    assert_text "Login successful"
  end

  test "starring from the catalog changes the button in place" do
    visit species_index_url
    click_button "Favourite Black tetra"
    assert_selector "button[aria-pressed=true]", count: 1
    assert_current_path species_index_path
    within("header") { click_link "Favourites" }
    assert_selector "#favourites article", count: 1
    click_button "Favourite Black tetra"
    assert_selector "#favourites button[aria-pressed=false]", count: 1 # still there, to undo
  end

  test "deleting your account asks first" do
    visit edit_user_url(User.find_by!(name: "tankowner"))
    fill_in "Your password", with: "secret123"
    click_button "Delete my account"
    within("dialog[open]") { click_button "Cancel" }
    assert User.exists?(name: "tankowner")
    click_button "Delete my account"
    within("dialog[open]") { click_button "Delete account" }
    assert_text "Your account has been deleted."
    assert_not User.exists?(name: "tankowner")
  end
end
