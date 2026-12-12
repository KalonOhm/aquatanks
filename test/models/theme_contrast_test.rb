require "test_helper"

# Reads the theme colours out of the stylesheet and checks that text stays
# readable in light and dark (WCAG AA: 4.5:1 for text, 3:1 for borders and icons).
class ThemeContrastTest < ActiveSupport::TestCase
  CSS = Rails.root.join("app/assets/stylesheets/application.tailwind.css").read
  THEMES = { "light" => ":root", "dark" => ".dark" }.transform_values do |selector|
    CSS[/^  #{Regexp.escape(selector)} \{(.*?)\}/m, 1].scan(/--color-([\w-]+): (\d+) (\d+) (\d+);/)
      .to_h { |name, *rgb| [name, rgb.map(&:to_i)] }
  end

  TEXT = [
    *%w[ink muted primary].product(%w[page surface]), *%w[ink muted].product(%w[sunken]),
    *%w[ink primary].product(%w[primary-soft]), %w[danger surface], %w[danger page],
    %w[on-primary primary], %w[on-primary primary-hover], %w[on-danger danger], %w[on-danger danger-hover],
    *%w[danger success warning freshwater brackish saltwater].map { |name| [name, "#{name}-soft"] },
  ]
  SHAPES = [%w[control surface], %w[control page], %w[favourite surface], %w[favourite page]]

  THEMES.each do |theme, colours|
    test "#{theme} colours are readable" do
      failures = { 4.5 => TEXT, 3.0 => SHAPES }.flat_map do |minimum, pairs|
        pairs.filter_map do |front, back|
          ratio = contrast(colours.fetch(front), colours.fetch(back))
          "#{front} on #{back} is #{ratio.round(2)}, needs #{minimum}" if ratio < minimum
        end
      end
      assert_empty failures
    end
  end

  test "both themes define the same colours" do
    assert_equal THEMES["light"].keys, THEMES["dark"].keys
  end

  private

  def contrast(a, b)
    light, dark = [luminance(a), luminance(b)].sort.reverse
    (light + 0.05) / (dark + 0.05)
  end

  def luminance(rgb)
    r, g, b = rgb.map { |v| (v /= 255.0) <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055)**2.4 }
    0.2126 * r + 0.7152 * g + 0.0722 * b
  end
end
