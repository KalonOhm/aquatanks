# Converts tank volumes between the stored unit (US gallons) and the viewer's
# preferred units (User#units: "us" or "metric"), and reads measurements out of text
module Units
  LITRES_PER_GALLON = 3.78541

  def self.to_gallons(value, units)
    return value if value.blank?
    units == "metric" ? (value.to_d / LITRES_PER_GALLON.to_d).round(2) : value.to_d
  end

  def self.from_gallons(gallons, units)
    return gallons if gallons.nil?
    units == "metric" ? gallons.to_d * LITRES_PER_GALLON.to_d : gallons.to_d
  end

  CM_PER_INCH = 2.54
  METRIC = { "mm" => 0.1, "cm" => 1, "m" => 100 }.freeze
  IMPERIAL = { "in" => CM_PER_INCH, "ft" => CM_PER_INCH * 12 }.freeze
  LENGTH_UNITS = %w[mm cm m in ft].freeze
  LENGTH_WITH_NUMBER = /
    (?<number>\d+(?:\.\d+)?)\+?\s*
    (?: (?<mm>mm|millimet(?:er|re)s?)\b | (?<cm>cm|centimet(?:er|re)s?)\b | (?<m>m|met(?:er|re)s?)\b |
        (?<in>(?:inches|inch|in)\b|["″”]) | (?<ft>(?:feet|foot|ft)\b|['′’]) )
  /ix

  # The longest length in text like "5.1–6.1 cm (2.0–2.4 in)" or "4\"", in cm;
  # nil without a number and a unit. Sizes are usually given twice, so only the
  # first system used is read: the other is a conversion, rounded or mistyped.
  def self.longest_cm(text)
    lengths = []
    plain(text).scan(LENGTH_WITH_NUMBER) { lengths << [$~[:number].to_f, LENGTH_UNITS.find { |unit| $~[unit] }] }
    return if lengths.empty?

    system = [METRIC, IMPERIAL].find { |units| units.key?(lengths.first.last) }
    longest = lengths.filter_map { |number, unit| number * system[unit] if system[unit] }.max
    longest.round(1) if longest.positive?
  end

  # The volume in text like "42.4 L (11 gal)" or "2,600 US gallons", in US gallons
  def self.gallons_in(text)
    text = plain(text)
    if (gallons = text[/(\d+(?:\.\d+)?)\+?\s*(?:U\.?S\.?\s*)?gal/i, 1])
      gallons.to_d
    elsif (litres = text[/(\d+(?:\.\d+)?)\+?\s*(?:L|lit(?:er|re)s?)\b/i, 1])
      (litres.to_d / LITRES_PER_GALLON.to_d).round(1)
    end
  end

  # Ordinary spaces (Wikipedia puts non-breaking ones before units) and no thousands commas
  def self.plain(text)
    text.to_s.gsub(/[[:space:]]+/, " ").gsub(/(?<=\d),(?=\d{3}\b)/, "")
  end
  private_class_method :plain
end
