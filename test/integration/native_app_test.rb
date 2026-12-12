require "test_helper"

# Requests from the Hotwire Native phone apps, recognised by their user agent
class NativeAppTest < ActionDispatch::IntegrationTest
  NATIVE = { "User-Agent" => "Hotwire Native Android; Turbo Native Android" }
  IOS = { "User-Agent" => "Mozilla/5.0 (iPhone) Hotwire Native iOS; Turbo Native iOS; bridge-components: []" }

  setup { @user = User.create!(name: "tankowner", email: "owner@ex.com", password: "secret123") }

  test "logging in from a phone app lasts after the app closes" do
    log_in headers: NATIVE, to: me_url
    assert_in_delta 30.days.from_now, session_cookie_expiry, 1.minute

    travel 10.days
    get root_url, headers: NATIVE
    assert_in_delta 30.days.from_now, session_cookie_expiry, 1.minute
  end

  test "logging in on the website ends with the browser session" do
    log_in
    assert_nil session_cookie_expiry
  end

  test "phone apps get no web nav, and the user's page has its links instead" do
    log_in headers: NATIVE, to: me_url
    get me_url, headers: NATIVE
    assert_select "h1", "My tanks"
    assert_select "header", 0
    assert_select "a[href='#{logout_path}']", 1

    get user_url(@user)
    assert_select "header", 1
  end

  test "the iOS app is recognised as a phone app too" do
    log_in headers: IOS, to: me_url
    assert_in_delta 30.days.from_now, session_cookie_expiry, 1.minute
    get me_url, headers: IOS
    assert_select "header", 0
  end

  test "a guest opening the Me tab gets the login page, with a way to sign up" do
    get me_url, headers: NATIVE
    assert_redirected_to login_url
    get login_url, headers: NATIVE
    assert_select "a[href='#{sign_up_path}']", 1
  end

  test "in phone apps a gallery photo opens on its own page, which keeps private tanks private" do
    tank = @user.aquariums.create!(size: 10, water_type: "Freshwater", public: false)
    tank.gallery_photos.attach(io: file_fixture("tank.jpg").open, filename: "tank.jpg", content_type: "image/jpeg")
    page = show_gallery_photo_aquarium_path(tank, tank.gallery_photos.first.id)

    get page, headers: NATIVE
    assert_redirected_to aquariums_url

    log_in headers: NATIVE, to: me_url
    get photos_aquarium_url(tank), headers: NATIVE
    assert_select "a[href='#{page}']"
    assert_select "title", tank.display_name # the app's title bar
    assert_select "a.tab[data-turbo-action=replace]:not([data-turbo-frame])", 3
    get page, headers: NATIVE
    assert_select "img[src='#{gallery_photo_aquarium_path(tank, tank.gallery_photos.first.id, :full)}']"
  end

  test "a message from a form in a modal survives the load nobody sees" do
    log_in headers: NATIVE, to: me_url
    tank = @user.aquariums.create!(size: 10, water_type: "Freshwater")
    from_form = NATIVE.merge("Accept" => "text/vnd.turbo-stream.html, text/html")
    add = -> { post add_species_url(species(:one)), params: { aquarium_id: tank.id, count: 1, return_to: "/species" }, headers: NATIVE }

    add.call
    get species_index_url, headers: from_form.merge("Referer" => add_species_url(species(:one), return_to: "/species"))
    get species_index_url, headers: NATIVE
    assert_select ".toast", /Added 1 Black tetra/
    get species_index_url, headers: NATIVE
    assert_select ".toast", 0

    # a form on an ordinary screen shows its message straight away, and only once
    add.call
    get species_index_url, headers: from_form.merge("Referer" => species_url(species(:one)))
    assert_select ".toast", 1
    get species_index_url, headers: NATIVE
    assert_select ".toast", 0
  end

  private
    def log_in(to: aquariums_url, **options)
      post login_url, params: { email: @user.email, password: "secret123" }, **options
      assert_redirected_to to
    end

    def session_cookie_expiry
      cookie = Array(response.headers["Set-Cookie"]).flat_map(&:lines).find { |line| line.start_with?("_aquatanks_session=") }
      assert cookie, "no session cookie was set"
      expires = cookie[/expires=([^;]+)/i, 1]
      Time.httpdate(expires) if expires
    end
end
