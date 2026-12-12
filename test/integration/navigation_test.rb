require "test_helper"

# The top bar, phone tab bar and footer, on old and redesigned pages alike
class NavigationTest < ActionDispatch::IntegrationTest
  test "guests get log in, sign up, species and the FAQ, but no tab bar" do
    get species_index_url
    [login_path, sign_up_path, species_index_path].each { |path| assert_select "header a[href='#{path}']" }
    assert_select "footer a[href='#{faq_path}']"
    assert_select ".tab-bar", 0
  end

  test "signed in, every old link still has a home" do
    user = sign_in_new_user
    tank = user.aquariums.create!(size: 10, water_type: "Freshwater")
    [species_index_url, aquarium_url(tank)].each do |url|
      get url
      [aquariums_path, species_index_path, me_path, edit_user_path(user), faq_path, logout_path].each do |path|
        assert_select "header a[href='#{path}']"
      end
      assert_select ".tab-bar a", 4
    end
    assert_select ".tab-bar a[aria-current=page]", /Tanks/
    get me_url
    assert_select ".tab-bar a[aria-current=page]", /Me/
  end
end
