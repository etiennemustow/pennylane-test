class IngredientNormalizer
  AMOUNT = /\A(?:(?:\d+\s+)?\d+(?:\/|\u2044)\d+|\d+(?:\.\d+)?|[¼½¾⅓⅔⅛⅜⅝⅞]|\d+\s*[¼½¾⅓⅔⅛⅜⅝⅞])\s*/
  UNIT = /\A(?:cups?|tablespoons?|teaspoons?|ounces?|pounds?|lbs?|grams?|kilograms?|milliliters?|liters?|cloves?|bunches?|slices?|cans?|packages?|pinches?|jars?|sticks?)\b\s*/i
  DESCRIPTORS = %w[
    chopped finely coarsely minced diced sliced grated shredded crushed peeled
    drained cooked uncooked fresh frozen dried ground large small medium boneless
    skinless optional divided softened melted room-temperature
  ].freeze

  def self.display_name(value)
    text = value.to_s.unicode_normalize(:nfkc).downcase.strip
    text = text.sub(AMOUNT, "").sub(UNIT, "")
    text = text.gsub(/\b(?:#{DESCRIPTORS.join('|')})\b/, " ")
    text.gsub(/\s+/, " ").gsub(/\A[,\s]+|[,\s]+\z/, "").strip
  end

  def self.call(value)
    display_name(value)
      .tr("’", "'")
      .gsub(/[^a-z0-9' -]/, " ")
      .gsub(/\s+/, " ")
      .strip
      .then { |name| name.empty? ? "" : name.singularize }
  end
end