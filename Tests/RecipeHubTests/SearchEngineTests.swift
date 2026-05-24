import XCTest
@testable import RecipeHub

final class SearchEngineTests: XCTestCase {
    func testNormalizerParsesIngredientsAndCuisineHints() {
        let normalizer = SearchNormalizer.shared

        XCTAssertEqual(
            normalizer.parseIngredientList("Scallions, prawns, scallions"),
            ["green onion", "shrimp"]
        )
        XCTAssertEqual(normalizer.canonicalCuisine(from: "Korean BBQ"), "Korean")
        XCTAssertEqual(normalizer.category(from: "quick meals"), .quickMeals)
    }

    func testPlannerBuildsMultiPassRequests() {
        let planner = SearchPlanner()
        let metadata = RecipeSourceMetadata(
            id: "test",
            displayName: "Test",
            trustTier: .canonical,
            supportsTitleSearch: true,
            supportsIngredientSearch: true,
            supportsCuisineSearch: true,
            supportsCategorySearch: true,
            defaultEnabled: true,
            timeoutNanoseconds: 1_000_000_000
        )

        let query = SearchQuery(
            text: "Korean BBQ",
            includedIngredients: ["beef"],
            excludedIngredients: [],
            cuisineHint: nil,
            categoryHint: nil,
            sortIntent: .relevance
        )

        let requests = planner.requests(for: metadata, query: query)

        XCTAssertTrue(requests.contains { $0.pass == .exactTitle })
        XCTAssertTrue(requests.contains { $0.pass == .ingredient && $0.mode.term == "beef" })
        XCTAssertTrue(requests.contains { $0.pass == .cuisine && $0.mode.term == "Korean" })
    }

    func testRankerDeduplicatesAndPrefersCanonicalSource() {
        let ranker = SearchRanker()
        let query = SearchQuery(text: "mandu", includedIngredients: ["pork"], excludedIngredients: [], cuisineHint: nil, categoryHint: nil, sortIntent: .relevance)
        let canonical = RecipeSourceMetadata(
            id: "mealdb",
            displayName: "TheMealDB",
            trustTier: .canonical,
            supportsTitleSearch: true,
            supportsIngredientSearch: true,
            supportsCuisineSearch: true,
            supportsCategorySearch: true,
            defaultEnabled: true,
            timeoutNanoseconds: 1_000_000_000
        )
        let community = RecipeSourceMetadata(
            id: "dummyjson",
            displayName: "DummyJSON",
            trustTier: .community,
            supportsTitleSearch: true,
            supportsIngredientSearch: true,
            supportsCuisineSearch: false,
            supportsCategorySearch: true,
            defaultEnabled: true,
            timeoutNanoseconds: 1_000_000_000
        )

        let baseRecipe = Recipe(
            title: "Traditional Korean Mandu",
            author: "Source",
            category: .dinner,
            cuisine: "Korean",
            ingredients: [Ingredient(name: "pork", quantity: "1", unit: "lb")],
            instructions: "Cook.",
            prepTimeMinutes: 20,
            cookTimeMinutes: 10,
            isLocal: false,
            dateCreated: Date(),
            sourceAPI: "DummyJSON",
            sourceNames: ["DummyJSON"],
            confidence: 52,
            sourceTrust: .community,
            difficulty: .medium,
            tags: ["dumplings"]
        )

        let ranked = ranker.rank(
            payloads: [
                SourceSearchPayload(source: community, request: SourceSearchRequest(query: query, mode: .title("mandu"), pass: .exactTitle), recipes: [baseRecipe]),
                SourceSearchPayload(source: canonical, request: SourceSearchRequest(query: query, mode: .ingredient("pork"), pass: .ingredient), recipes: [baseRecipe])
            ],
            query: query
        )

        XCTAssertEqual(ranked.count, 1)
        XCTAssertEqual(ranked.first?.sourceTrust, .canonical)
        XCTAssertTrue(ranked.first?.sourceNames.contains("TheMealDB") == true)
        XCTAssertTrue(ranked.first?.sourceNames.contains("DummyJSON") == true)
    }

    func testRankerRemovesExcludedIngredients() {
        let ranker = SearchRanker()
        let source = RecipeSourceMetadata(
            id: "mealdb",
            displayName: "TheMealDB",
            trustTier: .canonical,
            supportsTitleSearch: true,
            supportsIngredientSearch: true,
            supportsCuisineSearch: true,
            supportsCategorySearch: true,
            defaultEnabled: true,
            timeoutNanoseconds: 1_000_000_000
        )
        let query = SearchQuery(text: "satay", includedIngredients: [], excludedIngredients: ["peanut"], cuisineHint: nil, categoryHint: nil, sortIntent: .relevance)
        let recipe = Recipe(
            title: "Chicken Satay",
            author: "Source",
            category: .dinner,
            cuisine: "Thai",
            ingredients: [Ingredient(name: "peanut sauce", quantity: "1", unit: "cup")],
            instructions: "Cook.",
            prepTimeMinutes: 10,
            cookTimeMinutes: 10,
            isLocal: false,
            dateCreated: Date(),
            sourceAPI: "TheMealDB",
            sourceNames: ["TheMealDB"],
            confidence: 60,
            sourceTrust: .canonical,
            difficulty: .easy,
            tags: ["satay"]
        )

        let ranked = ranker.rank(
            payloads: [
                SourceSearchPayload(source: source, request: SourceSearchRequest(query: query, mode: .title("satay"), pass: .exactTitle), recipes: [recipe])
            ],
            query: query
        )

        XCTAssertTrue(ranked.isEmpty)
    }

    func testTheMealDBParserBuildsRecipe() {
        let source = TheMealDBSource()
        let meal: [String: Any] = [
            "strMeal": "Spicy Lentil Curry",
            "strCategory": "Vegetarian",
            "strArea": "Indian",
            "strInstructions": "Simmer everything together.",
            "strMealThumb": "https://example.com/curry.jpg",
            "strIngredient1": "Lentils",
            "strMeasure1": "2 cups",
            "strIngredient2": "Tomato",
            "strMeasure2": "1 can"
        ]

        let recipe = source.parseMeal(meal)

        XCTAssertEqual(recipe?.title, "Spicy Lentil Curry")
        XCTAssertEqual(recipe?.cuisine, "Indian")
        XCTAssertEqual(recipe?.ingredients.count, 2)
    }

    func testDummyJSONParserMapsMealType() {
        let source = DummyJSONSource()
        let item: [String: Any] = [
            "name": "Berry Parfait",
            "ingredients": ["Yogurt", "Berries"],
            "instructions": ["Layer", "Serve"],
            "prepTimeMinutes": 10,
            "cookTimeMinutes": 0,
            "difficulty": "Easy",
            "mealType": ["Dessert"],
            "rating": 4.7
        ]

        let recipe = source.parseDummyJSON(item)

        XCTAssertEqual(recipe?.category, .dessert)
        XCTAssertEqual(recipe?.difficulty, .easy)
        XCTAssertEqual(recipe?.sourceTrust, .community)
    }
}
