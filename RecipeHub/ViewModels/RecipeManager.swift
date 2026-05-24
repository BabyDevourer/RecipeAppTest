import Foundation
import Observation

@Observable
@MainActor
final class RecipeManager {
    var discoverRecipes: [Recipe] = []
    var similarRecipes: [Recipe] = []
    var recipeOfTheDay: Recipe?
    var kitchenRecipes: [Recipe] = []

    var isLoading = false
    var searchText = ""
    var includedIngredients: [String] = []
    var excludedIngredients: [String] = []
    var activeSourceCount = 0
    var completedSourceCount = 0
    var partialSourceNames: [String] = []
    var zeroResultSuggestions: [SearchSuggestion] = []
    var hasCompletedInitialFetch = false

    var selectedCuisine: Cuisine?
    var maxCookTime: Int?
    var selectedDifficulty: Difficulty?
    var selectedDiet: DietFilter = .none
    var sortBy: SortOption = .relevance

    var activeFilterCount: Int {
        var count = 0
        if !includedIngredients.isEmpty { count += 1 }
        if !excludedIngredients.isEmpty { count += 1 }
        if selectedCuisine != nil { count += 1 }
        if maxCookTime != nil { count += 1 }
        if selectedDifficulty != nil { count += 1 }
        if selectedDiet != .none { count += 1 }
        if sortBy != .relevance { count += 1 }
        return count
    }

    var hasIngredientFilters: Bool {
        !includedIngredients.isEmpty || !excludedIngredients.isEmpty
    }

    var searchDiagnosticsSummary: String {
        if partialSourceNames.isEmpty {
            return "Searched \(activeSourceCount) sources"
        }
        return "Searched \(completedSourceCount) of \(activeSourceCount) sources"
    }

    @ObservationIgnored private let persistence = PersistenceService.shared
    @ObservationIgnored private let searchCoordinator: SearchCoordinator
    @ObservationIgnored private let normalizer = SearchNormalizer.shared
    @ObservationIgnored private var searchCache: [String: SearchExecutionResult] = [:]
    @ObservationIgnored private var searchTask: Task<Void, Never>?

    init() {
        self.searchCoordinator = SearchCoordinator(
            sources: [
                SpoonacularSource(),
                EdamamSource(),
                TavilySource(),
                SerperSource(),
                TheMealDBSource(),
                TheCocktailDBSource(),
                DummyJSONSource(),
                TacoFancySource(),
                CuratedFallbackSource()
            ]
        )
        loadKitchenRecipes()
    }

    func loadKitchenRecipes() {
        do {
            kitchenRecipes = try persistence.load()
        } catch {
            print("Failed to load local recipes: \(error.localizedDescription)")
        }
    }

    func saveToKitchen(_ recipe: Recipe) {
        var newRecipe = recipe
        newRecipe.isLocal = true
        if !kitchenRecipes.contains(where: { $0.title.lowercased() == recipe.title.lowercased() }) {
            kitchenRecipes.append(newRecipe)
            persistKitchen()
        }
    }

    func addRecipe(_ recipe: Recipe) {
        kitchenRecipes.append(recipe)
        persistKitchen()
    }

    func deleteRecipe(at offsets: IndexSet) {
        kitchenRecipes.remove(atOffsets: offsets)
        persistKitchen()
    }

    func deleteRecipe(_ recipe: Recipe) {
        kitchenRecipes.removeAll { $0.id == recipe.id }
        persistKitchen()
    }

    func fetchDiscoverRecipes() async {
        isLoading = true
        let query = currentSearchQuery()

        if let cached = searchCache[query.cacheKey] {
            applySearch(result: cached)
            isLoading = false
            await fetchSimilarRecipes(basedOn: cached.recipes)
            return
        }

        let result = await searchCoordinator.execute(query)
        applySearch(result: result)
        isLoading = false

        if !result.diagnostics.hasPartialResults {
            if searchCache.count >= 30 {
                searchCache.removeAll()
            }
            searchCache[query.cacheKey] = result
        }

        if !result.recipes.isEmpty {
            await fetchSimilarRecipes(basedOn: result.recipes)
        } else {
            similarRecipes = []
        }
    }

    func fetchRecipeOfTheDay() async {
        let dayOfWeek = Calendar.current.component(.weekday, from: Date())

        switch dayOfWeek % 3 {
        case 0:
            let cocktailSource = TheCocktailDBSource()
            if let drink = await cocktailSource.fetchRandomDrink() {
                var featured = drink
                featured.confidence = 90
                featured.tags = Array(Set(featured.tags + ["Recipe of the Day"]))
                recipeOfTheDay = featured
                return
            }
        case 1:
            let dummySource = DummyJSONSource()
            if let recipes = try? await dummySource.search(request: SourceSearchRequest(query: SearchQuery(), mode: .discover, pass: .discover)),
               let recipe = recipes.randomElement() {
                var featured = recipe
                featured.confidence = 90
                featured.tags = Array(Set(featured.tags + ["Recipe of the Day"]))
                recipeOfTheDay = featured
                return
            }
        default:
            break
        }

        let mealDB = TheMealDBSource()
        if let recipes = try? await mealDB.search(request: SourceSearchRequest(query: SearchQuery(), mode: .discover, pass: .discover)),
           let featured = recipes.randomElement() {
            var highlighted = featured
            highlighted.confidence = 90
            highlighted.tags = Array(Set(highlighted.tags + ["Recipe of the Day"]))
            recipeOfTheDay = highlighted
        }
    }

    func searchTextChanged() {
        searchTask?.cancel()
        searchTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            await fetchDiscoverRecipes()
        }
    }

    func setIncludedIngredients(from rawValue: String) {
        includedIngredients = normalizer.parseIngredientList(rawValue)
    }

    func setExcludedIngredients(from rawValue: String) {
        excludedIngredients = normalizer.parseIngredientList(rawValue)
    }

    var includedIngredientsDisplayText: String {
        includedIngredients.joined(separator: ", ")
    }

    var excludedIngredientsDisplayText: String {
        excludedIngredients.joined(separator: ", ")
    }

    var filteredDiscoverRecipes: [Recipe] {
        var results = discoverRecipes

        if let cuisine = selectedCuisine {
            results = results.filter { ($0.cuisine ?? "").lowercased() == cuisine.rawValue.lowercased() }
        }

        if let maxTime = maxCookTime {
            results = results.filter { $0.totalTime <= maxTime }
        }

        if let difficulty = selectedDifficulty {
            results = results.filter { $0.difficulty == difficulty }
        }

        if selectedDiet != .none {
            let dietString = selectedDiet.rawValue.lowercased()
            results = results.filter { recipe in
                recipe.tags.contains { $0.lowercased().contains(dietString) }
            }
        }

        switch sortBy {
        case .relevance:
            break
        case .timeLowToHigh:
            results.sort { $0.totalTime < $1.totalTime }
        case .caloriesLowToHigh:
            results.sort { ($0.calories ?? 9_999) < ($1.calories ?? 9_999) }
        }

        return results
    }

    func resetFilters() {
        selectedCuisine = nil
        maxCookTime = nil
        selectedDifficulty = nil
        selectedDiet = .none
        sortBy = .relevance
        includedIngredients = []
        excludedIngredients = []
    }

    func clearCache() {
        searchCache.removeAll()
    }

    private func persistKitchen() {
        do {
            try persistence.save(kitchenRecipes)
        } catch {
            print("Failed to save local recipes: \(error.localizedDescription)")
        }
    }

    private func applySearch(result: SearchExecutionResult) {
        discoverRecipes = result.recipes
        zeroResultSuggestions = result.diagnostics.zeroResultSuggestions
        activeSourceCount = result.diagnostics.activeSourceCount
        completedSourceCount = result.diagnostics.completedSourceCount
        partialSourceNames = result.diagnostics.partialSources + result.diagnostics.failedSources
        hasCompletedInitialFetch = true
    }

    private func fetchSimilarRecipes(basedOn recipes: [Recipe]) async {
        guard let firstRecipe = recipes.first else {
            similarRecipes = []
            return
        }

        let query = SearchQuery(
            text: "",
            includedIngredients: [],
            excludedIngredients: excludedIngredients,
            cuisineHint: firstRecipe.cuisine,
            categoryHint: firstRecipe.category,
            sortIntent: .relevance
        )

        let result = await searchCoordinator.execute(query)
        let existingTitles = Set(recipes.map { normalizer.normalizedTitleKey($0.title) })
        similarRecipes = result.recipes.filter { !existingTitles.contains(normalizer.normalizedTitleKey($0.title)) }
            .prefix(8)
            .map { $0 }
    }

    private func currentSearchQuery() -> SearchQuery {
        SearchQuery(
            text: searchText,
            includedIngredients: includedIngredients,
            excludedIngredients: excludedIngredients,
            cuisineHint: selectedCuisine?.rawValue,
            categoryHint: nil,
            sortIntent: sortBy
        )
    }
}
