import Foundation

struct SearchNormalizer: Sendable {
    static let shared = SearchNormalizer()

    private let cuisineAliases: [String: String] = [
        "usa": "American",
        "american": "American",
        "uk": "British",
        "british": "British",
        "china": "Chinese",
        "chinese": "Chinese",
        "france": "French",
        "french": "French",
        "greece": "Greek",
        "greek": "Greek",
        "india": "Indian",
        "indian": "Indian",
        "italy": "Italian",
        "italian": "Italian",
        "japan": "Japanese",
        "japanese": "Japanese",
        "korea": "Korean",
        "korean": "Korean",
        "mexico": "Mexican",
        "mexican": "Mexican",
        "morocco": "Moroccan",
        "moroccan": "Moroccan",
        "spain": "Spanish",
        "spanish": "Spanish",
        "thailand": "Thai",
        "thai": "Thai",
        "turkey": "Turkish",
        "turkish": "Turkish",
        "vietnam": "Vietnamese",
        "vietnamese": "Vietnamese",
        "philippines": "Filipino",
        "filipino": "Filipino",
        "middle east": "Middle Eastern",
        "middle eastern": "Middle Eastern",
        "caribbean": "Caribbean",
        "africa": "African",
        "african": "African",
        "germany": "German",
        "german": "German"
    ]

    private let categoryAliases: [String: RecipeCategory] = [
        "breakfast": .breakfast,
        "brunch": .breakfast,
        "lunch": .lunch,
        "dinner": .dinner,
        "dessert": .dessert,
        "sweet": .dessert,
        "vegan": .vegan,
        "quick": .quickMeals,
        "quick meal": .quickMeals,
        "snack": .snacks,
        "appetizer": .snacks,
        "starter": .snacks,
        "salad": .salad,
        "soup": .soup,
        "seafood": .seafood,
        "pasta": .pasta,
        "drink": .drinks,
        "cocktail": .drinks
    ]

    private let ingredientSynonyms: [String: String] = [
        "garbanzo beans": "chickpea",
        "garbanzo bean": "chickpea",
        "scallions": "green onion",
        "scallion": "green onion",
        "spring onions": "green onion",
        "spring onion": "green onion",
        "aubergine": "eggplant",
        "capsicum": "bell pepper",
        "cilantro": "coriander",
        "courgette": "zucchini",
        "chilies": "chili",
        "chillies": "chili",
        "prawns": "shrimp",
        "yoghurt": "yogurt",
        "mince": "ground meat"
    ]

    func normalizeFreeText(_ text: String) -> String {
        let lowercased = text
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9\\s]", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let phrase = ingredientSynonyms[lowercased] ?? lowercased
        return singularizePhrase(phrase)
    }

    func normalizeIngredient(_ text: String) -> String {
        let normalized = normalizeFreeText(text)
        return ingredientSynonyms[normalized] ?? normalized
    }

    func parseIngredientList(_ text: String) -> [String] {
        text
            .split(whereSeparator: { $0 == "," || $0 == "\n" || $0 == ";" })
            .map { normalizeIngredient(String($0)) }
            .filter { !$0.isEmpty }
            .reduce(into: [String]()) { partialResult, ingredient in
                if !partialResult.contains(ingredient) {
                    partialResult.append(ingredient)
                }
            }
    }

    func canonicalCuisine(from raw: String?) -> String? {
        guard let raw, !raw.isEmpty else { return nil }
        let normalized = normalizeFreeText(raw)
        return cuisineAliases[normalized]
            ?? cuisineAliases.first(where: { normalized.contains($0.key) })?.value
    }

    func category(from raw: String?) -> RecipeCategory? {
        guard let raw, !raw.isEmpty else { return nil }
        let normalized = normalizeFreeText(raw)
        return categoryAliases[normalized]
            ?? categoryAliases.first(where: { normalized.contains($0.key) })?.value
    }

    func normalizedTitleKey(_ title: String) -> String {
        normalizeFreeText(title)
            .replacingOccurrences(of: " recipe", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func recipe(_ recipe: Recipe, matches ingredient: String) -> Bool {
        let normalizedIngredient = normalizeIngredient(ingredient)
        guard !normalizedIngredient.isEmpty else { return false }

        let ingredientNames = recipe.ingredients.map { normalizeIngredient($0.name) }
        let tagNames = recipe.tags.map(normalizeFreeText)
        let title = normalizeFreeText(recipe.title)
        let cuisine = normalizeFreeText(recipe.cuisine ?? "")

        return ingredientNames.contains(where: { $0.contains(normalizedIngredient) || normalizedIngredient.contains($0) })
            || tagNames.contains(where: { $0.contains(normalizedIngredient) })
            || title.contains(normalizedIngredient)
            || cuisine.contains(normalizedIngredient)
    }

    func recipe(_ recipe: Recipe, matchesExcludedIngredients excludedIngredients: [String]) -> Bool {
        excludedIngredients.contains { excludedIngredient in
            self.recipe(recipe, matches: excludedIngredient)
        }
    }

    func suggestions(for query: SearchQuery) -> [SearchSuggestion] {
        var suggestions: [SearchSuggestion] = []

        if let cuisine = canonicalCuisine(from: query.text) {
            suggestions.append(SearchSuggestion(text: "\(cuisine) dinner", reason: "Try a broader cuisine query"))
        }

        if let category = category(from: query.text) {
            suggestions.append(SearchSuggestion(text: category.rawValue, reason: "Search the category directly"))
        }

        if let firstIngredient = query.normalizedIncludedIngredients.first {
            suggestions.append(SearchSuggestion(text: "\(firstIngredient), chicken", reason: "Broaden the ingredient mix"))
            suggestions.append(SearchSuggestion(text: firstIngredient, reason: "Search that ingredient alone"))
        }

        if suggestions.isEmpty {
            suggestions = [
                SearchSuggestion(text: "Korean", reason: "Pivot to a cuisine search"),
                SearchSuggestion(text: "Pasta", reason: "Try a broader category"),
                SearchSuggestion(text: "Chicken", reason: "Start with a single ingredient")
            ]
        }

        return Array(suggestions.prefix(4))
    }

    private func singularizePhrase(_ phrase: String) -> String {
        phrase
            .split(separator: " ")
            .map { singularizeWord(String($0)) }
            .joined(separator: " ")
    }

    private func singularizeWord(_ word: String) -> String {
        if word.hasSuffix("ies"), word.count > 3 {
            return String(word.dropLast(3)) + "y"
        }
        if word.hasSuffix("ses"), word.count > 3 {
            return String(word.dropLast(2))
        }
        if word.hasSuffix("s"), word.count > 3, !word.hasSuffix("ss") {
            return String(word.dropLast())
        }
        return word
    }
}
