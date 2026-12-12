require "test_helper"

class StyleGuideTest < ActionDispatch::IntegrationTest
  test "shows every component, signed out and signed in" do
    get style_guide_url
    assert_response :success
    assert_select "h2", "Navigation"

    sign_in_new_user
    get style_guide_url
    assert_response :success
  end
end
