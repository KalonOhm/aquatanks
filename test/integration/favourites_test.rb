require "test_helper"

class FavouritesTest < ActionDispatch::IntegrationTest
  setup do
    @user = sign_in_new_user
    @other = User.create!(name: "otheruser", email: "other@ex.com", password: "secret123")
    @tank = @other.aquariums.create!(name: "Their tank", water_type: "Freshwater")
  end

  def star(record) = post(favourites_url, params: { type: record.class.name, id: record.id })
  def unstar(record) = delete(favourites_url, params: { type: record.class.name, id: record.id })
  def button(record, pressed) = "#favourite_#{record.model_name.param_key}_#{record.id} button[aria-pressed=#{pressed}]"

  test "species, tanks and people can be starred, found again and unstarred" do
    [[species(:one), nil], [@tank, "tanks"], [@other, "people"]].each do |record, tab|
      2.times { star record } # the second does nothing
      assert_equal 1, record.favourited_by.count
      get polymorphic_url(record)
      assert_select button(record, true), /Favourited/
      get favourites_url(show: tab)
      assert_select "#favourites article", 1
      assert_select button(record, true)
      assert_select ".tab[aria-current=page] .badge", "1"

      unstar record
      assert_equal 0, record.favourited_by.count
      get favourites_url(show: tab)
      assert_select "#favourites", 0
      get polymorphic_url(record)
      assert_select button(record, false)
    end
  end

  test "only the button is swapped" do
    post favourites_url, params: { type: "Aquarium", id: @tank.id, large: 1 }, as: :turbo_stream
    assert_select "turbo-stream[action=replace][target=favourite_aquarium_#{@tank.id}]", 1
    assert_match(/aria-pressed="true"/, response.body)
    assert_match "Favourited", response.body
  end

  test "can't star yourself, your own tank, or what you can't see" do
    mine = @user.aquariums.create!
    hidden = @other.aquariums.create!(public: false)
    custom = @other.custom_species.create!(common_name: "Secret fish")
    [@user, mine, hidden, custom].each do |record|
      star record
      assert_response :not_found
    end
    post favourites_url, params: { type: "SpeciesAlias", id: 1 }
    assert_response :not_found
    assert_equal 0, Favourite.count

    get polymorphic_url(mine)
    assert_select "form[action='#{favourites_path}']", 0
    get me_url
    assert_select "form[action='#{favourites_path}']", 0
  end

  test "a starred tank that turns private leaves the list" do
    star @tank
    @tank.update!(public: false)
    get favourites_url(show: "tanks")
    assert_select "#favourites", 0
    assert_select ".tab[aria-current=page] .badge", "0"
  end

  test "a tank's total is public, the list isn't" do
    star @tank
    delete logout_url
    get polymorphic_url(@tank)
    assert_match "1 favourite", response.body
    assert_select "form[action='#{favourites_path}']", 0
    get favourites_url
    assert_redirected_to login_url
    star @tank
    assert_redirected_to login_url
  end

  test "the catalog can show favourites only, with other filters" do
    star species(:one)
    star species(:two)
    get species_index_url(favourites: 1)
    assert_select "#species article", 2
    assert_select ".chip[aria-current]", /Favourites/
    get species_index_url(favourites: 1, category: "plant", q: "java")
    assert_select "#species article", 1
    assert_select "p[role=status]", /1 plant in your favourites, matching/
    delete logout_url
    get species_index_url(favourites: 1) # nothing to filter by for a guest
    assert_select "#species article", 3
  end

  test "buttons in a list don't add queries" do
    count = -> do
      total = 0
      ActiveSupport::Notifications.subscribed(->(*) { total += 1 }, "sql.active_record") { get aquariums_url }
      total
    end
    count.call
    before = count.call
    3.times { @other.aquariums.create!(water_type: "Freshwater") }
    assert_equal before, count.call
  end

  test "stars go when either side does" do
    star species(:one)
    star @tank
    star @other
    @other.destroy!
    assert_equal ["Species"], @user.favourites.pluck(:favouritable_type)
    @user.destroy!
    assert_equal 0, Favourite.count
  end
end
