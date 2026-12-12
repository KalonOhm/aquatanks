require "application_system_test_case"

# Turbo replaces the page body (nav included) without a full page load, so
# these check the phone menu still works after following a link.
class MobileMenuTest < ApplicationSystemTestCase
  setup { page.current_window.resize_to(500, 900) } # below the md breakpoint
  teardown { page.current_window.resize_to(1400, 1400) }

  test "the menu opens and closes, and still does after following a link" do
    visit root_url
    assert_no_selector "#mobile-menu"
    find("#hamburger-button").click
    assert_selector "#mobile-menu"
    find("#hamburger-button").click
    assert_no_selector "#mobile-menu"

    find("#hamburger-button").click
    within("#mobile-menu") { click_on "FAQ" }
    assert_current_path faq_path
    assert_no_selector "#mobile-menu"

    find("#hamburger-button").click
    assert_selector "#mobile-menu"
  end

  test "going back doesn't bring the menu back open" do
    visit root_url
    find("#hamburger-button").click
    within("#mobile-menu") { click_on "FAQ" }
    assert_current_path faq_path

    page.go_back
    assert_current_path root_path
    assert_no_selector "#mobile-menu"
    find("#hamburger-button").click
    assert_selector "#mobile-menu"
  end
end
