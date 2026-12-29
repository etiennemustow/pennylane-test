require "test_helper"

class IngredientNormalizerTest < ActiveSupport::TestCase
  test "removes amounts and units and normalizes simple plurals" do
    assert_equal "tomato", IngredientNormalizer.call("2 cups chopped tomatoes")
    assert_equal "egg", IngredientNormalizer.call("3 large eggs")
  end

  test "normalizes Unicode fractions in ingredient lines" do
    assert_equal "white sugar", IngredientNormalizer.call("⅔ cup white sugar")
  end
end