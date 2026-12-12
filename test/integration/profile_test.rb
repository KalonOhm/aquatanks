require "test_helper"

class ProfileTest < ActionDispatch::IntegrationTest
  setup do
    @user = sign_in_new_user
  end

  test "saves preferences" do
    patch user_url(@user), params: { user: { per_page: 50, units: "metric", theme: "dark", default_water: "saltwater",
                                             scientific_names_first: "1", strict_add_search: "1", default_tank_public: "0" } }
    assert_redirected_to edit_user_url(@user)

    @user.reload
    assert_equal [50, "metric", "dark", "saltwater"], [@user.per_page, @user.units, @user.theme, @user.default_water]
    assert @user.scientific_names_first
    assert @user.strict_add_search
    assert_not @user.default_tank_public
  end

  test "rejects a preference value that isn't offered" do
    patch user_url(@user), params: { user: { per_page: 7 } }
    assert_response :unprocessable_entity
    assert_equal 25, @user.reload.per_page
  end

  test "changing the password needs the current one" do
    patch user_url(@user), params: { user: { password: "newsecret1" } }
    assert_response :unprocessable_entity
    assert @user.reload.authenticate("secret123")

    patch user_url(@user), params: { user: { password: "newsecret1", current_password: "secret123" } }
    assert_redirected_to edit_user_url(@user)
    assert @user.reload.authenticate("newsecret1")
  end

  test "changing the email needs the current password, the name doesn't" do
    patch user_url(@user), params: { user: { email: "new@ex.com", name: "renamed" } }
    assert_response :unprocessable_entity
    assert_equal "tankowner@ex.com", @user.reload.email

    patch user_url(@user), params: { user: { name: "renamed" } }
    assert_equal "renamed", @user.reload.name
  end

  test "a blank new password leaves the password alone" do
    patch user_url(@user), params: { user: { password: "", theme: "light" } }
    assert_redirected_to edit_user_url(@user)
    assert @user.reload.authenticate("secret123")
  end

  test "long email addresses are fine" do
    email = "a.fishkeeper.with.a.rather.long.name@mail.example-aquarium-club.org"
    patch user_url(@user), params: { user: { email:, current_password: "secret123" } }
    assert_equal email, @user.reload.email
    delete logout_url
    post users_url, params: { user: { name: "second", email: "x.#{email}", password: "secret123" } }
    assert User.exists?(name: "second")
    assert_not User.new(name: "third", email: "#{'a' * 250}@ex.com", password: "secret123").valid?
  end

  test "the bio is on your page, as text" do
    patch user_url(@user), params: { user: { bio: "Shrimp & <b>moss</b>" } }
    get user_url(@user)
    assert_select "main p", "Shrimp & <b>moss</b>"
    patch user_url(@user), params: { user: { bio: "a" * 281 } }
    assert_response :unprocessable_entity
  end

  test "deleting your account needs your password and takes everything with it" do
    tank = @user.aquariums.create!(photo: fixture_file_upload("tank.jpg", "image/jpeg"))
    fish = @user.custom_species.create!(common_name: "Mystery fish")
    tank.add_species(fish)
    tank.add_species(species(:two), plan: true)

    ["", "wrong"].each do |delete_password|
      delete user_url(@user), params: { delete_password: }
      assert_response :unprocessable_entity
      assert_select ".alert-danger", /password isn't right/
    end
    assert User.exists?(@user.id)

    delete user_url(@user), params: { delete_password: "secret123" }
    assert_redirected_to root_url
    assert_not User.exists?(@user.id)
    assert_not Aquarium.exists?(tank.id)
    assert_not Species.exists?(fish.id)
    follow_redirect!
    assert_select "header a[href='#{login_path}']"
    get me_url
    assert_redirected_to login_url
  end

  test "can't delete someone else" do
    other = User.create!(name: "otheruser", email: "other@ex.com", password: "secret123")
    delete user_url(other), params: { delete_password: "secret123" }
    assert User.exists?(other.id)
    assert User.exists?(@user.id)
    delete logout_url
    delete user_url(other), params: { delete_password: "secret123" }
    assert User.exists?(other.id)
  end

  test "can't edit someone else" do
    other = User.create!(name: "otheruser", email: "other@ex.com", password: "secret123")
    patch user_url(other), params: { user: { theme: "dark" } }
    assert_equal "system", other.reload.theme
  end

  test "guests are sent to log in" do
    delete logout_url
    get edit_user_url(@user)
    assert_redirected_to login_url
  end
end
