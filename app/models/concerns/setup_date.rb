# When a tank was set up, as far as the owner remembers: "2023", "March 2025" or
# an exact day. Stored as set_up_on plus set_up_precision. The form edits it
# through three fields, set_up_year, set_up_month and set_up_day.
module SetupDate
  extend ActiveSupport::Concern

  PARTS = %w[year month day].freeze

  included do
    validate :apply_set_up_parts, if: -> { @set_up_parts }
    after_save { @set_up_parts = nil }
  end

  PARTS.each do |part|
    # What was typed, while a form is being corrected, otherwise what's saved
    define_method(:"set_up_#{part}") { (@set_up_parts || saved_set_up_parts)[part] }
    define_method(:"set_up_#{part}=") do |value|
      @set_up_parts = (@set_up_parts || saved_set_up_parts).merge(part => value.presence)
    end
  end

  private

  def saved_set_up_parts
    return {} unless set_up_on

    known = PARTS.first(PARTS.index(set_up_precision || "day") + 1)
    known.index_with { |part| set_up_on.public_send(part) }
  end

  def apply_set_up_parts
    typed = @set_up_parts.values_at(*PARTS)
    if typed.none?
      self.set_up_on = self.set_up_precision = nil
      return
    end

    year, month, day = typed.map { |value| Integer(value.to_s, 10, exception: false) if value }
    return errors.add(:set_up_on, "needs a year") unless typed[0]
    return errors.add(:set_up_on, "needs a month to go with the day") if typed[2] && !typed[1]
    unless year&.between?(1900, 9999) && Date.valid_date?(year, month || 1, day || 1) && typed.map(&:nil?) == [year, month, day].map(&:nil?)
      return errors.add(:set_up_on, "isn't a real date")
    end

    date = Date.new(year, month || 1, day || 1)
    # A day's grace: it may already be tomorrow where the owner lives
    return errors.add(:set_up_on, "can't be in the future") if date > Date.current + 1

    self.set_up_on = date
    self.set_up_precision = PARTS[typed.compact.size - 1]
  end
end
