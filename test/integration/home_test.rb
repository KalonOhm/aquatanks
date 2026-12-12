require "test_helper"

# The home page, the tank lists and the login and sign-up pages
class HomeTest < ActionDispatch::IntegrationTest
  def other = @other ||= User.create!(name: "otheruser", email: "other@ex.com", password: "secret123")
  def names(section) = css_select("#{section} h2 a").map(&:text)

  setup { Aquarium.destroy_all }

  test "guests see what the site is, the categories and public tanks only" do
    other.aquariums.create!(name: "Hidden", public: false)
    other.aquariums.create!(name: "Shown", size: 20, water_type: "Freshwater").add_species(species(:one))
    get root_url
    assert_select "main a[href='#{sign_up_path}']"
    assert_select "#my-tanks", 0
    assert_equal ["Shown"], names("#public-tanks")
    assert_select "#public-tanks p", "20 gallons, 1 species"
    Species::CATEGORIES.each { |category| assert_select "#browse a[href='#{species_index_path(category:)}']" }
    assert_select "#browse p", "1 species", 3
  end

  test "with no tanks at all it still works" do
    [root_url, aquariums_url, user_url(other)].each do |url|
      get url
      assert_response :success
    end
    sign_in_new_user
    get root_url
    assert_select "#my-tanks a[href='#{new_aquarium_path}']", "New tank"
  end

  test "tanks with a photo come first among other people's" do
    other.aquariums.create!(name: "Photo", photo: fixture_file_upload("tank.jpg", "image/jpeg"))
    other.aquariums.create!(name: "Newer, no photo")
    get root_url
    assert_equal ["Photo", "Newer, no photo"], names("#public-tanks")
  end

  test "signed in, your tanks come first and aren't repeated below" do
    user = sign_in_new_user
    5.times { |i| user.aquariums.create!(name: "Mine #{i}", public: i.even?) }
    other.aquariums.create!(name: "Theirs")
    get root_url
    assert_equal ["Mine 4", "Mine 3", "Mine 2", "Mine 1"], names("#my-tanks")
    assert_equal ["Theirs"], names("#public-tanks")
  end

  test "only the owner is shown how full a tank is" do
    user = sign_in_new_user
    species(:one).update!(adult_length_cm: 5.5) # normally read from its size, which fixtures skip
    tank = user.aquariums.create!(size: 1, water_type: "Freshwater")
    tank.add_species(species(:one), count: 9)
    [root_url, aquariums_url, me_url].each do |url|
      get url
      assert_select "article .badge-danger", "Overstocked"
    end
    delete logout_url
    [root_url, aquariums_url, user_url(user)].each do |url|
      get url
      assert_select "article", 1
      assert_select "article .badge-danger", 0
    end
  end

  test "lists don't run more queries for more tanks" do
    count = ->(url) do
      total = 0
      ActiveSupport::Notifications.subscribed(->(*) { total += 1 }, "sql.active_record") { get url }
      total
    end
    add = -> { other.aquariums.create!(size: 20, water_type: "Freshwater").add_species(species(:one)) }
    add.call
    [root_url, aquariums_url].each { get _1 } # anything loaded only once
    before = [root_url, aquariums_url].map(&count)
    2.times { add.call }
    assert_equal before, [root_url, aquariums_url].map(&count)
  end

  test "someone else's page is named after them" do
    other.aquariums.create!(name: "Shown")
    sign_in_new_user
    get user_url(other)
    assert_select "h1", "otheruser's tanks"
    assert_select "main a[href='#{new_aquarium_path}']", 0
  end

  test "a failed login says so and keeps the email" do
    post login_url, params: { email: "nobody@ex.com", password: "wrong" }
    assert_response :unprocessable_entity
    assert_select "[role=alert]", /don't match/
    assert_select "input[name=email][value='nobody@ex.com']"
    assert_select "input[name=password][value]", 0
  end

  test "signing up explains what's wrong, then signs you in" do
    post users_url, params: { user: { name: "abc", email: "new@ex.com", password: "secret123" } }
    assert_response :unprocessable_entity
    assert_select "[role=alert] li", /too short/
    post users_url, params: { user: { name: "newcomer", email: "new@ex.com", password: "secret123" } }
    follow_redirect!
    assert_select "h1", "Hello, newcomer"
  end
end
