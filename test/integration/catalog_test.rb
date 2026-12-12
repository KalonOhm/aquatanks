require "test_helper"

# The species catalog's filters and a species' own page
class CatalogTest < ActionDispatch::IntegrationTest
  def names = css_select("#species h2 a").map(&:text)
  def chip(label) = css_select(".chip").find { |link| link.text == label }
  def tank(user = @user, **) = user.aquariums.create!(size: 20, water_type: "Freshwater", **)

  test "filter chips turn on, combine, and turn off again" do
    get species_index_url, params: { q: "black" }
    assert_equal ["Black tetra", "Black urchin"], names
    get chip("Fish")["href"]
    assert_equal ["Black tetra"], names
    assert_equal "true", chip("Fish")["aria-current"]
    assert_select "[role=status]", /1 fish, matching “black”/
    get chip("Fish")["href"]
    get chip("Saltwater")["href"]
    assert_equal ["Black urchin"], names
  end

  test "turning off your default water shows every water" do
    sign_in_new_user(default_water: "saltwater")
    get species_index_url
    assert_equal "true", chip("Saltwater")["aria-current"]
    get chip("Saltwater")["href"]
    assert_equal 3, names.size
    get chip("Plants")["href"]
    assert_equal ["Java fern"], names
  end

  test "fits my tanks is offered once there's a tank, and hides wrong water and giants" do
    @user = sign_in_new_user
    Species.create!(common_name: "Oscar", size: "45 cm", preferred_water: "freshwater")
    get species_index_url, params: { fits: 1 }
    assert_nil chip("Fits my tanks")
    assert_equal 4, names.size

    tank
    get species_index_url
    get chip("Fits my tanks")["href"]
    assert_equal ["Black tetra", "Java fern"], names
    tank(size: 300)
    get species_index_url, params: { fits: 1 }
    assert_equal ["Black tetra", "Java fern", "Oscar"], names
  end

  test "Species.fitting agrees with the warnings on the tank page" do
    @user = sign_in_new_user
    %w[freshwater saltwater].push(nil).product([nil, "10 cm", "22 cm", "23 cm", "60 cm"], [nil, 10, 20, 30], %w[fish plant amphibian]).each_with_index do |(water, size, min, category), i|
      Species.create!(common_name: "s#{i}", preferred_water: water, size:, min_tank_gallons: min, category:)
    end
    [tank, tank(size: nil), tank(size: 0), tank(size: 55.5, water_type: "Saltwater")].each do |tank|
      expected = Species.all.select { |species| tank.suits?(species) && !tank.outgrown_by?(species) }
      assert_equal expected.map(&:id).sort, Species.fitting([tank]).ids.sort, tank.attributes
    end
    assert_empty Species.fitting([tank(water_type: nil)])
  end

  test "nothing found says so" do
    get species_index_url, params: { q: "zzzzzz" }
    assert_select ".empty h2", "No species found"
  end

  test "a species page shows the public tanks it lives in, and your own private ones only to you" do
    species = species(:one)
    @user = sign_in_new_user
    tank(name: "Secret", public: false).add_species(species, count: 3)
    tank(name: "Shown").add_species(species, count: 5)
    tank(name: "Died out").aquarium_species.create!(species:, count: 0)
    tank(name: "Someday").add_species(species, count: 2, plan: true)

    get species_url(species)
    assert_equal ["Shown"], css_select("#kept-in h3").map(&:text)
    assert_equal ["2 planned for Someday", "3 in Secret", "5 in Shown"], css_select("#my-tanks li").map { _1.text.strip }.sort

    delete logout_url
    get species_url(species)
    assert_equal ["Shown"], css_select("#kept-in h3").map(&:text)
    assert_select "#my-tanks", 0
    assert_no_match "Secret", response.body
  end

  test "often kept with needs two public tanks sharing both" do
    @user = sign_in_new_user
    tetra, fern, urchin = species(:one), species(:two), species(:three)
    [[true, [tetra, fern, urchin]], [true, [tetra, fern]], [false, [tetra, urchin]]].each do |public, list|
      shared = tank(public:)
      list.each { shared.add_species(_1) }
    end
    get species_url(tetra)
    assert_equal ["Java fern"], css_select("#kept-with h2 a").map(&:text)
    assert_equal 2, tetra.aquarium_species.joins(:aquarium).where(aquariums: { public: true }).count
  end

  test "pictures ask Wikipedia for a bigger size and fall back to the stored one, then a drawing" do
    species = species(:one)
    stored = "https://upload.wikimedia.org/a/120px-pic_99px-x.jpg"
    species.update!(image_url: stored)
    get species_url(species)
    assert_select "img[src='https://upload.wikimedia.org/a/500px-pic_99px-x.jpg'][data-stored='#{stored}'][onerror*='species-fish']"
    get species_url(species(:two))
    assert_select "img[src*='species-plant']"
  end
end
