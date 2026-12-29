module Api
  module V1
    class RecipesController < ApplicationController
      def index
        recipes = Recipe.order(:title)
        recipes = recipes.where("title ILIKE ?", "%#{Recipe.sanitize_sql_like(params[:query].to_s)}%") if params[:query].present?
        render json: { recipes: recipes.limit(60).map { |recipe| recipe_payload(recipe) } }
      end

      def show
        recipe = Recipe.includes(recipe_ingredients: :ingredient).find(params[:id])
        render json: { recipe: recipe_payload(recipe).merge(
          ingredients: recipe.recipe_ingredients.map do |recipe_ingredient|
            {
              name: recipe_ingredient.ingredient.name,
              original_text: recipe_ingredient.original_text,
              quantity: recipe_ingredient.quantity,
              unit: recipe_ingredient.unit
            }
          end
        ) }
      end

      def match
        ingredients = params[:ingredients]
        unless ingredients.is_a?(Array) && ingredients.all? { |ingredient| ingredient.is_a?(String) }
          return render json: { error: "ingredients must be an array of names" }, status: :unprocessable_entity
        end

        render json: { recipes: RecipeMatcher.new(ingredients).call }
      end

      private

      def recipe_payload(recipe)
        {
          id: recipe.id,
          title: recipe.title,
          prep_time: recipe.prep_time,
          cook_time: recipe.cook_time,
          rating: recipe.rating&.to_f,
          cuisine: recipe.cuisine,
          category: recipe.category,
          author: recipe.author,
          image_url: recipe.image_url
        }
      end
    end
  end
end