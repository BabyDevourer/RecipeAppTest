import Foundation

struct TheMealDBSource: RecipeSource {
    let metadata = RecipeSourceMetadata(
        id: "mealdb",
        displayName: "TheMealDB",
        trustTier: .canonical,
        supportsTitleSearch: true,
        supportsIngredientSearch: true,
        supportsCuisineSearch: true,
        supportsCategorySearch: true,
        defaultEnabled: true,
        timeoutNanoseconds: 2_500_000_000
    )

    func search(request: SourceSearchRequest) async throws -> [Recipe] {
        switch request.mode {
        case .discover:
            return try await fetchMeals(path: "search.php?s=chicken")
        case .title(let title):
            return try await fetchMeals(path: "search.php?s=\(title)")
        case .ingredient(let ingredient):
            let ids = try await fetchMealIDs(path: "filter.php?i=\(ingredient)")
            return try await lookupMeals(ids: ids)
        case .cuisine(let cuisine):
            let ids = try await fetchMealIDs(path: "filter.php?a=\(cuisine)")
            return try await lookupMeals(ids: ids)
        case .category(let category):
            let ids = try await fetchMealIDs(path: "filter.php?c=\(category)")
            return try await lookupMeals(ids: ids)
        }
    }

    func parseMeal(_ meal: [String: Any]) -> Recipe? {
        let title = meal["strMeal"] as? String ?? "Unknown Recipe"
        let categoryString = meal["strCategory"] as? String ?? ""
        let areaString = meal["strArea"] as? String ?? ""
        let instructions = meal["strInstructions"] as? String ?? ""
        let thumbURLString = meal["strMealThumb"] as? String ?? ""
        let sourceStr = meal["strSource"] as? String
        let tagsStr = meal["strTags"] as? String
        let tags = tagsStr?.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } ?? []

        var ingredients: [Ingredient] = []
        for index in 1...20 {
            guard let rawName = meal["strIngredient\(index)"] as? String else { continue }
            let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { continue }

            let measure = (meal["strMeasure\(index)"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            ingredients.append(Ingredient(name: name, quantity: measure, unit: nil))
        }

        let totalTime = max(20, min(80, 15 + (ingredients.count * 5)))
        return Recipe(
            title: title,
            author: metadata.displayName,
            category: mapCategory(categoryString),
            cuisine: Cuisine.from(area: areaString)?.rawValue ?? areaString,
            ingredients: ingredients,
            instructions: instructions,
            prepTimeMinutes: totalTime / 3,
            cookTimeMinutes: totalTime - (totalTime / 3),
            imageURL: URL(string: thumbURLString),
            sourceURL: sourceStr.flatMap(URL.init(string:)),
            isLocal: false,
            dateCreated: Date(),
            sourceAPI: metadata.displayName,
            sourceNames: [metadata.displayName],
            confidence: 62,
            sourceTrust: metadata.trustTier,
            difficulty: estimateDifficulty(ingredientCount: ingredients.count),
            tags: tags
        )
    }

    private func fetchMeals(path: String) async throws -> [Recipe] {
        guard let object = try await requestObject(path: path),
              let meals = object["meals"] as? [[String: Any]] else {
            return []
        }
        return meals.compactMap(parseMeal)
    }

    private func fetchMealIDs(path: String) async throws -> [String] {
        guard let object = try await requestObject(path: path),
              let meals = object["meals"] as? [[String: Any]] else {
            return []
        }

        return meals
            .compactMap { $0["idMeal"] as? String }
            .prefix(8)
            .map { $0 }
    }

    private func lookupMeals(ids: [String]) async throws -> [Recipe] {
        guard !ids.isEmpty else { return [] }
        return try await withThrowingTaskGroup(of: Recipe?.self) { group in
            for id in ids {
                group.addTask {
                    guard let object = try await requestObject(path: "lookup.php?i=\(id)"),
                          let meals = object["meals"] as? [[String: Any]],
                          let meal = meals.first else {
                        return nil
                    }
                    return parseMeal(meal)
                }
            }

            var results: [Recipe] = []
            for try await recipe in group {
                if let recipe {
                    results.append(recipe)
                }
            }
            return results
        }
    }

    private func requestObject(path: String) async throws -> [String: Any]? {
        let urlString = "https://www.themealdb.com/api/json/v1/\(APIKeys.mealDBKey)/\(path)"
        guard let encoded = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encoded) else {
            return nil
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONSerialization.jsonObject(with: data) as? [String: Any]
    }

    private func mapCategory(_ value: String) -> RecipeCategory {
        let lower = value.lowercased()
        if lower.contains("dessert") { return .dessert }
        if lower.contains("breakfast") { return .breakfast }
        if lower.contains("vegan") || lower.contains("vegetarian") { return .vegan }
        if lower.contains("seafood") { return .seafood }
        if lower.contains("pasta") { return .pasta }
        if lower.contains("side") || lower.contains("starter") || lower.contains("snack") { return .snacks }
        return .dinner
    }

    private func estimateDifficulty(ingredientCount: Int) -> Difficulty {
        switch ingredientCount {
        case 0...5: return .easy
        case 6...10: return .medium
        default: return .hard
        }
    }
}

struct TheCocktailDBSource: RecipeSource {
    let metadata = RecipeSourceMetadata(
        id: "cocktaildb",
        displayName: "CocktailDB",
        trustTier: .canonical,
        supportsTitleSearch: true,
        supportsIngredientSearch: true,
        supportsCuisineSearch: false,
        supportsCategorySearch: true,
        defaultEnabled: true,
        timeoutNanoseconds: 2_000_000_000
    )

    func search(request: SourceSearchRequest) async throws -> [Recipe] {
        switch request.mode {
        case .discover:
            return try await fetchDrinks(path: "search.php?s=margarita")
        case .title(let title):
            return try await fetchDrinks(path: "search.php?s=\(title)")
        case .ingredient(let ingredient):
            let ids = try await fetchDrinkIDs(path: "filter.php?i=\(ingredient)")
            return try await lookupDrinks(ids: ids)
        case .cuisine:
            return []
        case .category(let category):
            let term = category.lowercased().contains("drink") ? "Cocktail" : category
            let ids = try await fetchDrinkIDs(path: "filter.php?c=\(term)")
            return try await lookupDrinks(ids: ids)
        }
    }

    func parseDrink(_ drink: [String: Any]) -> Recipe? {
        let name = drink["strDrink"] as? String ?? "Unknown Cocktail"
        let instructions = drink["strInstructions"] as? String ?? ""
        let thumbStr = drink["strDrinkThumb"] as? String ?? ""
        let categoryStr = drink["strCategory"] as? String ?? ""
        let glassType = drink["strGlass"] as? String ?? ""
        let isAlcoholic = (drink["strAlcoholic"] as? String ?? "").lowercased().contains("alcohol")

        var ingredients: [Ingredient] = []
        for index in 1...15 {
            guard let rawName = drink["strIngredient\(index)"] as? String else { continue }
            let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { continue }

            let measure = (drink["strMeasure\(index)"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            ingredients.append(Ingredient(name: name, quantity: measure, unit: nil))
        }

        var tags = ["cocktail", "drink"]
        if !glassType.isEmpty { tags.append(glassType) }
        if !categoryStr.isEmpty { tags.append(categoryStr) }
        tags.append(isAlcoholic ? "alcoholic" : "non-alcoholic")

        return Recipe(
            title: name,
            author: metadata.displayName,
            category: .drinks,
            ingredients: ingredients,
            instructions: instructions,
            prepTimeMinutes: 5,
            cookTimeMinutes: 0,
            servings: 1,
            imageURL: URL(string: thumbStr),
            isLocal: false,
            dateCreated: Date(),
            sourceAPI: metadata.displayName,
            sourceNames: [metadata.displayName],
            confidence: 58,
            sourceTrust: metadata.trustTier,
            difficulty: ingredients.count > 6 ? .medium : .easy,
            tags: tags
        )
    }

    func fetchRandomDrink() async -> Recipe? {
        do {
            let recipes = try await fetchDrinks(path: "random.php")
            return recipes.first
        } catch {
            return nil
        }
    }

    private func fetchDrinks(path: String) async throws -> [Recipe] {
        guard let object = try await requestObject(path: path),
              let drinks = object["drinks"] as? [[String: Any]] else {
            return []
        }
        return drinks.compactMap(parseDrink)
    }

    private func fetchDrinkIDs(path: String) async throws -> [String] {
        guard let object = try await requestObject(path: path),
              let drinks = object["drinks"] as? [[String: Any]] else {
            return []
        }

        return drinks
            .compactMap { $0["idDrink"] as? String }
            .prefix(8)
            .map { $0 }
    }

    private func lookupDrinks(ids: [String]) async throws -> [Recipe] {
        guard !ids.isEmpty else { return [] }
        return try await withThrowingTaskGroup(of: Recipe?.self) { group in
            for id in ids {
                group.addTask {
                    guard let object = try await requestObject(path: "lookup.php?i=\(id)"),
                          let drinks = object["drinks"] as? [[String: Any]],
                          let drink = drinks.first else {
                        return nil
                    }
                    return parseDrink(drink)
                }
            }

            var results: [Recipe] = []
            for try await recipe in group {
                if let recipe {
                    results.append(recipe)
                }
            }
            return results
        }
    }

    private func requestObject(path: String) async throws -> [String: Any]? {
        let urlString = "https://www.thecocktaildb.com/api/json/v1/\(APIKeys.cocktailDBKey)/\(path)"
        guard let encoded = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encoded) else {
            return nil
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONSerialization.jsonObject(with: data) as? [String: Any]
    }
}

struct DummyJSONSource: RecipeSource {
    let metadata = RecipeSourceMetadata(
        id: "dummyjson",
        displayName: "DummyJSON",
        trustTier: .community,
        supportsTitleSearch: true,
        supportsIngredientSearch: true,
        supportsCuisineSearch: false,
        supportsCategorySearch: true,
        defaultEnabled: true,
        timeoutNanoseconds: 1_600_000_000
    )

    func search(request: SourceSearchRequest) async throws -> [Recipe] {
        switch request.mode {
        case .discover:
            return try await fetchRecipes(path: "/recipes?limit=18")
        case .title(let title):
            return try await fetchRecipes(path: "/recipes/search?q=\(title)&limit=12")
        case .ingredient(let ingredient):
            return try await fetchRecipes(path: "/recipes/search?q=\(ingredient)&limit=12")
        case .cuisine:
            return []
        case .category(let category):
            let allRecipes = try await fetchRecipes(path: "/recipes?limit=30")
            return allRecipes.filter {
                $0.category == SearchNormalizer.shared.category(from: category)
                    || $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(category) })
            }
        }
    }

    func parseDummyJSON(_ item: [String: Any]) -> Recipe? {
        let name = item["name"] as? String ?? "Unknown Recipe"
        let ingredientsList = item["ingredients"] as? [String] ?? []
        let instructionsList = item["instructions"] as? [String] ?? []
        let prepTime = item["prepTimeMinutes"] as? Int ?? 15
        let cookTime = item["cookTimeMinutes"] as? Int ?? 15
        let servings = item["servings"] as? Int
        let difficultyStr = item["difficulty"] as? String ?? "Medium"
        let cuisine = item["cuisine"] as? String
        let caloriesPerServing = item["caloriesPerServing"] as? Int
        let tags = item["tags"] as? [String] ?? []
        let imageStr = item["image"] as? String
        let rating = item["rating"] as? Double ?? 0
        let mealType = item["mealType"] as? [String] ?? []

        let ingredients = ingredientsList.map { Ingredient(name: $0, quantity: "", unit: nil) }
        let instructions = instructionsList.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n")

        let difficulty: Difficulty
        switch difficultyStr.lowercased() {
        case "easy": difficulty = .easy
        case "hard": difficulty = .hard
        default: difficulty = .medium
        }

        let category = mapMealType(mealType)
        let confidence = rating >= 4.5 ? 64 : (rating >= 4 ? 58 : 50)

        return Recipe(
            title: name,
            author: metadata.displayName,
            category: category,
            cuisine: cuisine,
            ingredients: ingredients,
            instructions: instructions,
            prepTimeMinutes: prepTime,
            cookTimeMinutes: cookTime,
            calories: caloriesPerServing,
            servings: servings,
            imageURL: imageStr.flatMap(URL.init(string:)),
            isLocal: false,
            dateCreated: Date(),
            sourceAPI: metadata.displayName,
            sourceNames: [metadata.displayName],
            confidence: confidence,
            sourceTrust: metadata.trustTier,
            difficulty: difficulty,
            tags: tags
        )
    }

    private func fetchRecipes(path: String) async throws -> [Recipe] {
        let urlString = "https://dummyjson.com\(path)"
        guard let encoded = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encoded) else {
            return []
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        guard let object = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let recipes = object["recipes"] as? [[String: Any]] else {
            return []
        }

        return recipes.compactMap(parseDummyJSON)
    }

    private func mapMealType(_ types: [String]) -> RecipeCategory {
        for value in types {
            let lower = value.lowercased()
            if lower.contains("breakfast") { return .breakfast }
            if lower.contains("lunch") { return .lunch }
            if lower.contains("dessert") || lower.contains("sweet") { return .dessert }
            if lower.contains("snack") || lower.contains("appetizer") || lower.contains("side") { return .snacks }
            if lower.contains("drink") || lower.contains("beverage") { return .drinks }
        }
        return .dinner
    }
}

struct TacoFancySource: RecipeSource {
    let metadata = RecipeSourceMetadata(
        id: "tacofancy",
        displayName: "TacoFancy",
        trustTier: .community,
        supportsTitleSearch: true,
        supportsIngredientSearch: true,
        supportsCuisineSearch: false,
        supportsCategorySearch: true,
        defaultEnabled: true,
        timeoutNanoseconds: 1_500_000_000
    )

    func search(request: SourceSearchRequest) async throws -> [Recipe] {
        let queryTerm = request.mode.term ?? ""
        let related = isTacoRelated(queryTerm) || request.pass == .discover
        guard related || request.mode == .category(RecipeCategory.dinner.rawValue) || request.mode == .category(RecipeCategory.snacks.rawValue) else {
            return []
        }

        return try await withThrowingTaskGroup(of: Recipe?.self) { group in
            for _ in 0..<2 {
                group.addTask {
                    try await fetchRandomTaco()
                }
            }

            var recipes: [Recipe] = []
            for try await recipe in group {
                if let recipe {
                    recipes.append(recipe)
                }
            }
            return recipes
        }
    }

    private func fetchRandomTaco() async throws -> Recipe? {
        guard let url = URL(string: "https://taco-randomizer.herokuapp.com/random/?full-taco=true") else {
            return nil
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        guard let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return parseTaco(object)
    }

    private func parseTaco(_ taco: [String: Any]) -> Recipe? {
        let baseLayer = taco["base_layer"] as? [String: Any]
        let mixin = taco["mixin"] as? [String: Any]
        let condiment = taco["condiment"] as? [String: Any]
        let seasoning = taco["seasoning"] as? [String: Any]
        let shell = taco["shell"] as? [String: Any]

        let baseName = baseLayer?["name"] as? String ?? "Mystery"
        let shellName = shell?["name"] as? String ?? "Taco Shell"
        let title = "\(baseName) Taco in \(shellName)"

        var ingredients: [Ingredient] = []
        for component in [baseLayer, mixin, condiment, seasoning, shell] {
            if let name = component?["name"] as? String {
                ingredients.append(Ingredient(name: name, quantity: "1", unit: "serving"))
            }
        }

        var instructionParts: [String] = []
        if let recipe = baseLayer?["recipe"] as? String { instructionParts.append("Base: \(String(recipe.prefix(180)))") }
        if let recipe = mixin?["recipe"] as? String { instructionParts.append("Mixin: \(String(recipe.prefix(180)))") }
        if let recipe = condiment?["recipe"] as? String { instructionParts.append("Condiment: \(String(recipe.prefix(180)))") }
        if let recipe = seasoning?["recipe"] as? String { instructionParts.append("Seasoning: \(String(recipe.prefix(180)))") }

        return Recipe(
            title: title,
            author: metadata.displayName,
            category: .dinner,
            cuisine: "Mexican",
            ingredients: ingredients,
            instructions: instructionParts.isEmpty ? "Assemble the taco ingredients and serve immediately." : instructionParts.joined(separator: "\n\n"),
            prepTimeMinutes: 20,
            cookTimeMinutes: 12,
            servings: 2,
            isLocal: false,
            dateCreated: Date(),
            sourceAPI: metadata.displayName,
            sourceNames: [metadata.displayName],
            confidence: 48,
            sourceTrust: metadata.trustTier,
            difficulty: .easy,
            tags: ["taco", "Mexican", "fusion"]
        )
    }

    private func isTacoRelated(_ value: String) -> Bool {
        let lower = value.lowercased()
        return lower.isEmpty || lower.contains("taco") || lower.contains("mexican") || lower.contains("tortilla")
    }
}

struct CuratedFallbackSource: RecipeSource {
    let metadata = RecipeSourceMetadata(
        id: "curated",
        displayName: "Curated",
        trustTier: .fallback,
        supportsTitleSearch: true,
        supportsIngredientSearch: true,
        supportsCuisineSearch: true,
        supportsCategorySearch: true,
        defaultEnabled: true,
        timeoutNanoseconds: 400_000_000
    )

    func search(request: SourceSearchRequest) async throws -> [Recipe] {
        let normalizedTerm = SearchNormalizer.shared.normalizeFreeText(request.mode.term ?? request.query.text)
        let term = normalizedTerm.isEmpty ? "chicken" : normalizedTerm

        return curatedRecipes.filter { recipe in
            switch request.pass {
            case .ingredient:
                return SearchNormalizer.shared.recipe(recipe, matches: term)
            case .cuisine:
                return SearchNormalizer.shared.normalizeFreeText(recipe.cuisine ?? "") == SearchNormalizer.shared.normalizeFreeText(term)
            case .category:
                return recipe.category == SearchNormalizer.shared.category(from: term)
            case .exactTitle:
                return SearchNormalizer.shared.normalizedTitleKey(recipe.title).contains(term)
            case .discover, .curatedFallback:
                return SearchNormalizer.shared.normalizedTitleKey(recipe.title).contains(term)
                    || SearchNormalizer.shared.recipe(recipe, matches: term)
                    || SearchNormalizer.shared.normalizeFreeText(recipe.cuisine ?? "").contains(term)
            }
        }
    }

    private var curatedRecipes: [Recipe] {
        [
            Recipe(
                title: "Traditional Korean Mandu",
                author: metadata.displayName,
                category: .dinner,
                cuisine: "Korean",
                ingredients: [
                    Ingredient(name: "Ground Pork", quantity: "1", unit: "lb"),
                    Ingredient(name: "Napa Cabbage", quantity: "12", unit: "oz"),
                    Ingredient(name: "Firm Tofu", quantity: "1", unit: "block"),
                    Ingredient(name: "Mandu Wrappers", quantity: "1", unit: "pack"),
                    Ingredient(name: "Soy Sauce", quantity: "3", unit: "tbsp"),
                    Ingredient(name: "Sesame Oil", quantity: "2", unit: "tsp"),
                    Ingredient(name: "Green Onions", quantity: "4", unit: "stalks"),
                    Ingredient(name: "Garlic", quantity: "4", unit: "cloves")
                ],
                instructions: "1. Squeeze moisture from chopped cabbage. 2. Mix pork, tofu, cabbage, soy sauce, sesame oil, garlic, and green onion. 3. Fill wrappers and seal. 4. Steam or pan-fry until cooked through.",
                prepTimeMinutes: 40,
                cookTimeMinutes: 15,
                calories: 220,
                protein: 14,
                fat: 10,
                carbs: 18,
                servings: 6,
                imageURL: URL(string: "https://www.maangchi.com/wp-content/uploads/2008/04/mandu_plate.jpg"),
                isLocal: false,
                dateCreated: Date(),
                sourceAPI: metadata.displayName,
                sourceNames: [metadata.displayName],
                confidence: 72,
                sourceTrust: metadata.trustTier,
                difficulty: .medium,
                tags: ["Korean", "dumplings", "steamed"]
            ),
            Recipe(
                title: "Crispy Buttermilk Fried Chicken",
                author: metadata.displayName,
                category: .dinner,
                cuisine: "American",
                ingredients: [
                    Ingredient(name: "Chicken Thighs", quantity: "3", unit: "lbs"),
                    Ingredient(name: "Buttermilk", quantity: "2", unit: "cups"),
                    Ingredient(name: "Flour", quantity: "2", unit: "cups"),
                    Ingredient(name: "Smoked Paprika", quantity: "2", unit: "tsp"),
                    Ingredient(name: "Garlic Powder", quantity: "1", unit: "tsp")
                ],
                instructions: "Marinate the chicken in buttermilk, dredge in seasoned flour, and fry until golden and fully cooked.",
                prepTimeMinutes: 20,
                cookTimeMinutes: 25,
                calories: 380,
                protein: 28,
                fat: 22,
                carbs: 18,
                servings: 4,
                imageURL: URL(string: "https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?w=600"),
                isLocal: false,
                dateCreated: Date(),
                sourceAPI: metadata.displayName,
                sourceNames: [metadata.displayName],
                confidence: 70,
                sourceTrust: metadata.trustTier,
                difficulty: .medium,
                tags: ["comfort food", "crispy", "classic"]
            ),
            Recipe(
                title: "Classic Korean Bibimbap",
                author: metadata.displayName,
                category: .dinner,
                cuisine: "Korean",
                ingredients: [
                    Ingredient(name: "Short Grain Rice", quantity: "2", unit: "cups"),
                    Ingredient(name: "Ground Beef", quantity: "8", unit: "oz"),
                    Ingredient(name: "Spinach", quantity: "4", unit: "oz"),
                    Ingredient(name: "Bean Sprouts", quantity: "4", unit: "oz"),
                    Ingredient(name: "Carrots", quantity: "2", unit: "medium"),
                    Ingredient(name: "Gochujang", quantity: "3", unit: "tbsp"),
                    Ingredient(name: "Eggs", quantity: "4", unit: "large")
                ],
                instructions: "Cook the rice, prepare the beef and vegetables separately, then assemble everything in bowls with gochujang and a fried egg.",
                prepTimeMinutes: 30,
                cookTimeMinutes: 20,
                calories: 520,
                protein: 25,
                fat: 18,
                carbs: 62,
                servings: 4,
                imageURL: URL(string: "https://images.unsplash.com/photo-1553163147-622ab57be1c7?w=600"),
                isLocal: false,
                dateCreated: Date(),
                sourceAPI: metadata.displayName,
                sourceNames: [metadata.displayName],
                confidence: 74,
                sourceTrust: metadata.trustTier,
                difficulty: .medium,
                tags: ["Korean", "rice bowl", "vegetables"]
            )
        ]
    }
}
