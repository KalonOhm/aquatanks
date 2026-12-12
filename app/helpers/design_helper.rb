# Building blocks for the design system; the matching CSS classes are in
# application.tailwind.css, and /style-guide shows them all.
module DesignHelper
  # Inline SVG icons in Lucide's style: 24×24, 2px round strokes, in the text colour
  ICONS = {
    alert: '<path d="m21.7 18-8-14a2 2 0 0 0-3.4 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.7-3"/><path d="M12 9v4"/><path d="M12 17h.01"/>',
    check: '<path d="M20 6 9 17l-5-5"/>',
    chevron_down: '<path d="m6 9 6 6 6-6"/>',
    chevron_left: '<path d="m15 18-6-6 6-6"/>',
    chevron_right: '<path d="m9 18 6-6-6-6"/>',
    compass: '<circle cx="12" cy="12" r="10"/><path d="m16.2 7.8-2.1 6.3-6.3 2.1 2.1-6.3z"/>',
    droplet: '<path d="M12 22a7 7 0 0 0 7-7c0-2-1-3.9-3-5.5S12.5 5 12 2.5C11.5 5 10 7.9 8 9.5S5 13 5 15a7 7 0 0 0 7 7z"/>',
    fish: '<path d="M2 12c3-5 10-6.5 14.5-1.5L21.5 7v10l-5-3.5C12 18.5 5 17 2 12z"/><path d="M7 11.5h.01"/>',
    home: '<path d="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1z"/>',
    info: '<circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/>',
    lock: '<rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
    log_out: '<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="m16 17 5-5-5-5"/><path d="M21 12H9"/>',
    minus: '<path d="M5 12h14"/>',
    more: '<circle cx="5" cy="12" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="19" cy="12" r="1"/>',
    pencil: '<path d="M21.2 6.8a2.8 2.8 0 0 0-4-4L3.8 16.2a2 2 0 0 0-.5.8L2 21.4a.5.5 0 0 0 .6.6L7 20.7a2 2 0 0 0 .8-.5z"/><path d="m15 5 4 4"/>',
    plus: '<path d="M5 12h14"/><path d="M12 5v14"/>',
    search: '<circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>',
    starfish: '<path d="M10.5 4A1.6 1.6 0 0 1 13.5 4Q14 9.8 19.7 8.5A1.6 1.6 0 0 1 20.6 11.4Q15.2 13.7 18.3 18.7A1.6 1.6 0 0 1 15.8 20.4Q12 16 8.2 20.4A1.6 1.6 0 0 1 5.7 18.7Q8.8 13.7 3.4 11.4A1.6 1.6 0 0 1 4.3 8.5Q10 9.8 10.5 4z"/>',
    trash: '<path d="M3 6h18"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6"/><path d="M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>',
    upload: '<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><path d="m17 8-5-5-5 5"/><path d="M12 3v12"/>',
    user: '<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>',
    x: '<path d="M18 6 6 18"/><path d="m6 6 12 12"/>',
  }.freeze

  # Decorative, so screen readers skip it: a button with only an icon needs an aria-label.
  # filled: true colours the shape in (a favourited starfish).
  def icon(name, size: "h-5 w-5", filled: false, **options)
    tag.svg ICONS.fetch(name).html_safe,
      viewBox: "0 0 24 24", fill: filled ? "currentColor" : "none", stroke: "currentColor",
      "stroke-width": 2, "stroke-linecap": "round", "stroke-linejoin": "round",
      aria: { hidden: true }, class: ["flex-none", size, options.delete(:class)], **options
  end

  # Which navigation link to mark as current
  def nav_section
    return :home if current_page?(root_path)
    return :me if current_page?(me_path) || (controller_name == "users" && @user&.persisted? && @user == current_user)

    { "aquariums" => :tanks, "species" => :species }[controller_name]
  end

  # Room at the end of the page for the tab bar fixed over it on phones
  def body_tab_bar_space
    "pb-20 md:pb-0" if logged_in? && !hotwire_native_app?
  end

  # For a <details class="menu"> dropdown: closes it on Escape, an outside click or leaving the page
  def menu_data
    { controller: "menu-dropdown",
      action: "click@window->menu-dropdown#closeOutside keydown.esc@window->menu-dropdown#escape turbo:before-cache@document->menu-dropdown#close" }
  end

  # Species#preferred_water value => [label, classes for the badge, classes for tank_placeholder].
  # Class names are written out in full so Tailwind finds them.
  WATER_STYLES = {
    "freshwater" => ["Freshwater", "badge-freshwater", "bg-freshwater-soft text-freshwater"],
    "brackish_water" => ["Brackish", "badge-brackish", "bg-brackish-soft text-brackish"],
    "saltwater" => ["Saltwater", "badge-saltwater", "bg-saltwater-soft text-saltwater"],
  }.freeze

  # Takes a Species#preferred_water / Aquarium#species_water value; nothing for an unknown one
  def water_badge(water)
    label, badge_class = WATER_STYLES[water]
    tag.span(safe_join([icon(:droplet, size: "h-3 w-3"), label]), class: ["badge", badge_class]) if label
  end

  # Stands in for a missing tank photo: rippling water in the water type's colour
  # (wide: for a banner rather than a card, so the waves aren't stretched)
  def tank_placeholder(water, wide: false, **options)
    colours = WATER_STYLES.dig(water, 2) || "bg-sunken text-muted"
    waves = [60, 85, 110, 135].each_with_index.map do |y, i|
      tag.path d: "M-40 #{y}q25 -14 50 0t#{Array.new(wide ? 25 : 5, '50 0').join(' ')}", transform: "translate(#{i * -17} 0)", opacity: 0.16 + i * 0.1
    end
    tag.div class: ["overflow-hidden", colours, options.delete(:class)], **options do
      tag.svg safe_join(waves), viewBox: (wide ? "0 30 1200 120" : "0 0 200 150"), preserveAspectRatio: "xMidYMid slice",
        fill: "none", stroke: "currentColor", "stroke-width": 2.5, "stroke-linecap": "round",
        aria: { hidden: true }, class: "h-full w-full"
    end
  end
end
