require "test_helper"

class Api::V1::RecipesControllerTest < ActionDispatch::IntegrationTest
  test "match endpoint returns ranked percentages and missing ingredients" do
    tomato = Ingredient.create!(name: "tomato", normalized_name: "tomato")
    rice = Ingredient.create!(name: "rice", normalized_name: "rice")
    onion = Ingredient.create!(name: "onion", normalized_name: "onion")
    recipe = Recipe.create!(title: "Tomato rice")
    [tomato, rice, onion].each do |ingredient|
      recipe.recipe_ingredients.create!(ingredient: ingredient, original_text: ingredient.name)
    end

    post "/api/v1/recipes/match", params: { ingredients: ["tomatoes", "rice"] }, as: :json

    assert_response :success
    result = response.parsed_body.fetch("recipes").first
    assert_equal recipe.id, result.fetch("id")
    assert_equal 67, result.fetch("match_percentage")
    assert_equal ["tomato", "rice"], result.fetch("matched_ingredients")
    assert_equal ["onion"], result.fetch("missing_ingredients")
  end

  test "match endpoint rejects a non-array ingredient value" do
    post "/api/v1/recipes/match", params: { ingredients: "tomato" }, as: :json

    assert_response :unprocessable_entity
    assert_equal "ingredients must be an array of names", response.parsed_body.fetch("error")
  end

  test "recipe details include original ingredient lines" do
    ingredient = Ingredient.create!(name: "all-purpose flour", normalized_name: "all-purpose flour")
    recipe = Recipe.create!(title: "Quick bread")
    recipe.recipe_ingredients.create!(ingredient: ingredient, original_text: "1 cup all-purpose flour")

    get "/api/v1/recipes/#{recipe.id}"

    assert_response :success
    assert_equal "1 cup all-purpose flour", response.parsed_body.dig("recipe", "ingredients", 0, "original_text")
  end
end