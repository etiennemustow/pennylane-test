require "json"
require "zlib"

namespace :recipes do
  desc "Import recipes from the supplied recipe-scrapers JSON dataset"
  task import: :environment do
    path = ENV.fetch("FILE", Rails.root.join("data/recipes-en.json.gz").to_s)
    raise "Recipe dataset not found: #{path}" unless File.file?(path)

    contents = if path.end_with?(".gz")
      Zlib::GzipReader.open(path, &:read)
    else
      File.read(path)
    end
    rows = JSON.parse(contents)
    timestamp = Time.current
    normalized_rows = rows.filter_map do |row|
      title = row["title"].to_s.strip
      next if title.empty?

      ingredients = Array(row["ingredients"]).filter_map do |text|
        name = IngredientNormalizer.display_name(text)
        normalized_name = IngredientNormalizer.call(text)
        next if name.empty? || normalized_name.empty?

        { name: name, normalized_name: normalized_name, original_text: text }
      end.uniq { |ingredient| ingredient[:normalized_name] }

      {
        title: title,
        prep_time: row["prep_time"],
        cook_time: row["cook_time"],
        rating: row["ratings"],
        cuisine: row["cuisine"],
        category: row["category"],
        author: row["author"],
        image_url: row["image"],
        ingredients: ingredients
      }
    end.uniq { |row| row[:title] }

    ingredient_names = normalized_rows.flat_map { |row| row[:ingredients] }
      .uniq { |ingredient| ingredient[:normalized_name] }
    Ingredient.insert_all(ingredient_names.map do |ingredient|
      { name: ingredient[:name], normalized_name: ingredient[:normalized_name], created_at: timestamp, updated_at: timestamp }
    end, unique_by: :index_ingredients_on_normalized_name) if ingredient_names.any?

    ingredient_ids = Ingredient.pluck(:normalized_name, :id).to_h
    Recipe.upsert_all(normalized_rows.map do |row|
      row.except(:ingredients).merge(created_at: timestamp, updated_at: timestamp)
    end, unique_by: :index_recipes_on_title)

    recipe_ids = Recipe.pluck(:title, :id).to_h
    RecipeIngredient.delete_all
    associations = normalized_rows.flat_map do |row|
      row[:ingredients].filter_map do |ingredient|
        ingredient_id = ingredient_ids[ingredient[:normalized_name]]
        next unless ingredient_id

        {
          recipe_id: recipe_ids[row[:title]],
          ingredient_id: ingredient_id,
          original_text: ingredient[:original_text],
          created_at: timestamp,
          updated_at: timestamp
        }
      end
    end
    associations.each_slice(1_000) { |batch| RecipeIngredient.insert_all(batch) }
    Ingredient.where.missing(:recipe_ingredients).delete_all

    puts "Imported #{normalized_rows.length} recipes and #{ingredient_names.length} unique ingredients."
  end
end