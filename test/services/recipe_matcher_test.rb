require "test_helper"

class RecipeMatcherTest < ActiveSupport::TestCase
  test "ranks exact matches before partial matches and reports missing ingredients" do
    chicken = Ingredient.create!(name: "chicken", normalized_name: "chicken")
    rice = Ingredient.create!(name: "rice", normalized_name: "rice")
    eggs = Ingredient.create!(name: "egg", normalized_name: "egg")
    soy_sauce = Ingredient.create!(name: "soy sauce", normalized_name: "soy sauce")

    exact = Recipe.create!(title: "Chicken and rice")
    [chicken, rice].each do |ingredient|
      exact.recipe_ingredients.create!(ingredient: ingredient, original_text: ingredient.name)
    end
      one_ingredient = Recipe.create!(title: "A single egg")
      one_ingredient.recipe_ingredients.create!(ingredient: eggs, original_text: eggs.name)
    partial = Recipe.create!(title: "Chicken fried rice")
    [chicken, rice, eggs, soy_sauce].each do |ingredient|
      partial.recipe_ingredients.create!(ingredient: ingredient, original_text: ingredient.name)
    end

    results = RecipeMatcher.new(["Chicken", "rice", "RICE", "eggs"]).call

    assert_equal [exact.id, one_ingredient.id, partial.id], results.map { |result| result[:id] }
    assert_equal 100, results.first[:match_percentage]
    assert_equal 100, results.second[:match_percentage]
    assert_equal 75, results.last[:match_percentage]
    assert_equal ["soy sauce"], results.last[:missing_ingredients]
  end

  test "returns no recipes for empty or unmatched ingredients" do
    Recipe.create!(title: "A recipe")

    assert_empty RecipeMatcher.new([]).call
    assert_empty RecipeMatcher.new(["dragon fruit"]).call
  end
end