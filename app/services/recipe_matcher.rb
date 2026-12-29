class RecipeMatcher
  LIMIT = 60

  def initialize(ingredients)
    @available = Array(ingredients).filter_map do |ingredient|
      normalized = IngredientNormalizer.call(ingredient)
      normalized unless normalized.empty?
    end.uniq
  end

  def call
    return [] if @available.empty?

    Recipe.includes(recipe_ingredients: :ingredient).filter_map do |recipe|
      required = recipe.recipe_ingredients.map(&:ingredient)
      next if required.empty?

      matched, missing = required.partition { |ingredient| @available.include?(ingredient.normalized_name) }
      next if matched.empty?

      {
        id: recipe.id,
        title: recipe.title,
        image_url: recipe.image_url,
        prep_time: recipe.prep_time,
        cook_time: recipe.cook_time,
        rating: recipe.rating&.to_f,
        category: recipe.category,
        match_percentage: (matched.length * 100.0 / required.length).round,
        matched_ingredients: matched.map(&:name),
        missing_ingredients: missing.map(&:name),
        total_ingredients: required.length,
        sort_score: matched.length.to_f / required.length
      }
    end.sort_by do |result|
      [-result[:sort_score], result[:missing_ingredients].length, -result[:matched_ingredients].length, result[:title].downcase]
    end.first(LIMIT).map { |result| result.except(:sort_score) }
  end
end