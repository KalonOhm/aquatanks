require "test_helper"

class UnitsTest < ActiveSupport::TestCase
  test "the longest length in size text" do
    { "50 cm (19.5 in)" => 50, "5.1–6.1 cm (2.0–2.4 in)" => 6.1, "3 in (7.6 cm)" => 7.6, '25"' => 63.5, "70'" => 2133.6,
      "Mantle: 25 cm (9.8 in) Arms: 1 m (3.3 ft)" => 100, "10cm (3.9in)" => 10, "15+ cm (6+ in)" => 15,
      "30 centimetres" => 30, "15 inches" => 38.1, "45 mm" => 4.5, "1,000 mm" => 100, "?" => nil, "7" => nil, "0 cm" => nil, nil => nil }
      .each { |text, cm| cm.nil? ? assert_nil(Units.longest_cm(text), text) : assert_in_delta(cm, Units.longest_cm(text), 0.01, text) }
  end

  test "the gallons in tank size text" do
    { "42.4 L (11 gal)" => 11, "10 U.S. gal (38 L)" => 10, "50 liters" => 13.2, "30 Gallons" => 30,
      "Needs at least a 2,600 US gallons (9,800 L) tank" => 2600 }
      .each { |text, gallons| assert_in_delta gallons, Units.gallons_in(text), 0.01, text }
    assert_nil Units.gallons_in("large")
    assert_nil Units.gallons_in(nil)
  end
end
