require "test_helper"

class AquariumTest < ActiveSupport::TestCase
  setup do
    user = User.create!(name: "tankowner", email: "owner@ex.com", password: "secret123")
    @tank = user.aquariums.create!(size: 10, water_type: "Freshwater")
  end

  test "a tank without a name goes by its owner's" do
    assert_equal "tankowner's aquarium", @tank.display_name
    @tank.name = "Living room reef"
    assert_equal "Living room reef", @tank.display_name
  end

  test "the setup date keeps as much as is known" do
    { ["2023", "", ""] => ["2023-01-01", "year"], ["2025", "3", ""] => ["2025-03-01", "month"],
      ["2025", "3", "14"] => ["2025-03-14", "day"], ["", "", ""] => [nil, nil] }.each do |(year, month, day), (date, precision)|
      assert @tank.update(set_up_year: year, set_up_month: month, set_up_day: day)
      tank = Aquarium.find(@tank.id)
      assert_equal [date, precision], [tank.set_up_on&.to_s, tank.set_up_precision]
      assert_equal [year, month, day], [tank.set_up_year, tank.set_up_month, tank.set_up_day].map(&:to_s)
    end
  end

  test "impossible setup dates are refused and what was typed is kept" do
    { ["2025", "2", "30"] => "isn't a real date", ["", "3", ""] => "needs a year", ["2025", "", "4"] => "needs a month",
      ["25", "", ""] => "isn't a real date", ["2025", "x", ""] => "isn't a real date",
      [(Date.current.year + 1).to_s, "12", ""] => "future" }.each do |(year, month, day), message|
      assert_not @tank.update(set_up_year: year, set_up_month: month, set_up_day: day)
      assert_match message, @tank.errors[:set_up_on].to_sentence
      assert_equal [year, month, day], [@tank.set_up_year, @tank.set_up_month, @tank.set_up_day].map(&:to_s)
    end
  end

  test "saving other things leaves the setup date alone" do
    @tank.update!(set_up_year: 2025, set_up_month: 3)
    @tank.update!(name: "Reef")
    assert_equal [Date.new(2025, 3, 1), "month"], @tank.reload.values_at(:set_up_on, :set_up_precision)
  end
end
