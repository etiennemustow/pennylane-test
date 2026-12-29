class CreateRecipeCatalog < ActiveRecord::Migration[8.1]
  def change
    create_table :recipes do |t|
      t.string :title, null: false
      t.integer :prep_time
      t.integer :cook_time
      t.decimal :rating, precision: 3, scale: 2
      t.string :cuisine
      t.string :category
      t.string :author
      t.string :image_url
      t.timestamps
    end
    add_index :recipes, :title, unique: true

    create_table :ingredients do |t|
      t.string :name, null: false
      t.string :normalized_name, null: false
      t.timestamps
    end
    add_index :ingredients, :normalized_name, unique: true

    create_table :recipe_ingredients do |t|
      t.references :recipe, null: false, foreign_key: true
      t.references :ingredient, null: false, foreign_key: true
      t.decimal :quantity, precision: 8, scale: 2
      t.string :unit
      t.string :original_text, null: false
      t.timestamps
    end
    add_index :recipe_ingredients, %i[recipe_id ingredient_id], unique: true
  end
end