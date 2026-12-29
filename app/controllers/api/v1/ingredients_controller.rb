module Api
  module V1
    class IngredientsController < ApplicationController
      def index
        query = IngredientNormalizer.call(params[:query])
        ingredients = Ingredient.order(:name)
        ingredients = ingredients.where("normalized_name ILIKE ?", "%#{Ingredient.sanitize_sql_like(query)}%") if query.present?

        render json: { ingredients: ingredients.limit(12).map { |ingredient| { name: ingredient.name } } }
      end
    end
  end
end