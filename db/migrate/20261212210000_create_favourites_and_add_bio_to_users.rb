class CreateFavouritesAndAddBioToUsers < ActiveRecord::Migration[8.1]
  def change
    # A user's favourite species, tanks and people
    create_table :favourites do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.references :favouritable, polymorphic: true, null: false
      t.timestamps
      t.index [:user_id, :favouritable_type, :favouritable_id], unique: true, name: "index_favourites_uniqueness"
    end

    add_column :users, :bio, :string
  end
end
