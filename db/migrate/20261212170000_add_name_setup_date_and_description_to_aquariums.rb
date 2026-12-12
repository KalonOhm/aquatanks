class AddNameSetupDateAndDescriptionToAquariums < ActiveRecord::Migration[8.1]
  def change
    add_column :aquariums, :name, :string
    add_column :aquariums, :description, :string
    # How much of the date is known: day, month or year. The rest of set_up_on is
    # filled with 1s ("March 2025" is 2025-03-01 with precision month).
    add_column :aquariums, :set_up_on, :date
    add_column :aquariums, :set_up_precision, :string
  end
end
