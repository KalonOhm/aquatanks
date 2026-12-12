class AddStockingToSpeciesAndPlans < ActiveRecord::Migration[8.1]
  def change
    # Read from the size text whenever it changes (Species#adult_length_cm)
    add_column :species, :adult_length_cm, :decimal, precision: 7, scale: 1
    # From Wikipedia's "Tank size" column, which few species have
    add_column :species, :min_tank_gallons, :decimal, precision: 8, scale: 1

    # Species a tank's owner is considering, apart from what's actually in it
    create_table :planned_species do |t|
      t.references :aquarium, null: false, foreign_key: true, index: false
      t.references :species, null: false, foreign_key: true
      t.integer :count, null: false, default: 1
      t.string :note
      t.timestamps
      t.index [:aquarium_id, :species_id], unique: true
    end

    reversible do |dir|
      dir.up do
        say_with_time("reading adult lengths from the size text") do
          suppress_messages do
            select_rows("SELECT id, size FROM species WHERE size IS NOT NULL").each do |id, size|
              length = Units.longest_cm(size)
              execute("UPDATE species SET adult_length_cm = #{length.to_f} WHERE id = #{id.to_i}") if length
            end
          end
        end
      end
    end
  end
end
