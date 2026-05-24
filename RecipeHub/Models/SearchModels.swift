import Foundation

enum SearchSourceTrust: String, Codable, Hashable, CaseIterable, Sendable {
    case fallback
    case community
    case verified
    case canonical

    var rankBoost: Int {
        switch self {
        case .fallback: return 0
        case .community: return 10
        case .verified: return 18
        case .canonical: return 26
        }
    }

    var badgeText: String {
        switch self {
        case .fallback: return "Fallback"
        case .community: return "Community"
        case .verified: return "Verified"
        case .canonical: return "Canonical"
        }
    }
}

enum SearchMatchReason: String, Codable, CaseIterable, Hashable, Sendable {
    case exactTitle
    case ingredient
    case cuisine
    case category
    case discover
    case curatedFallback

    var displayText: String {
        switch self {
        case .exactTitle: return "Exact title"
        case .ingredient: return "Matched ingredient"
        case .cuisine: return "Matched cuisine"
        case .category: return "Matched category"
        case .discover: return "Broader discovery"
        case .curatedFallback: return "Curated fallback"
        }
    }
}

struct SearchSuggestion: Identifiable, Hashable, Codable, Sendable {
    let text: String
    let reason: String

    var id: String {
        "\(text)|\(reason)"
    }
}

struct SearchDiagnostics: Codable, Hashable, Sendable {
    var searchedSources: [String] = []
    var completedSources: [String] = []
    var partialSources: [String] = []
    var failedSources: [String] = []
    var zeroResultSuggestions: [SearchSuggestion] = []

    var activeSourceCount: Int {
        searchedSources.count
    }

    var completedSourceCount: Int {
        completedSources.count
    }

    var hasPartialResults: Bool {
        !partialSources.isEmpty || !failedSources.isEmpty
    }
}

struct SearchExecutionResult: Sendable {
    let recipes: [Recipe]
    let diagnostics: SearchDiagnostics
}

struct SearchQuery: Hashable, Codable, Sendable {
    var text: String = ""
    var includedIngredients: [String] = []
    var excludedIngredients: [String] = []
    var cuisineHint: String?
    var categoryHint: RecipeCategory?
    var sortIntent: SortOption = .relevance

    var hasFilters: Bool {
        !includedIngredients.isEmpty || !excludedIngredients.isEmpty || cuisineHint != nil || categoryHint != nil
    }

    var isEmpty: Bool {
        normalizedText.isEmpty && includedIngredients.isEmpty && excludedIngredients.isEmpty && cuisineHint == nil && categoryHint == nil
    }

    var normalizedText: String {
        SearchNormalizer.shared.normalizeFreeText(text)
    }

    var normalizedIncludedIngredients: [String] {
        includedIngredients.map(SearchNormalizer.shared.normalizeIngredient).filter { !$0.isEmpty }
    }

    var normalizedExcludedIngredients: [String] {
        excludedIngredients.map(SearchNormalizer.shared.normalizeIngredient).filter { !$0.isEmpty }
    }

    var resolvedCuisineHint: String? {
        SearchNormalizer.shared.canonicalCuisine(from: cuisineHint ?? text)
    }

    var resolvedCategoryHint: RecipeCategory? {
        categoryHint ?? SearchNormalizer.shared.category(from: text)
    }

    var cacheKey: String {
        let parts = [
            normalizedText,
            normalizedIncludedIngredients.joined(separator: ","),
            normalizedExcludedIngredients.joined(separator: ","),
            resolvedCuisineHint ?? "",
            resolvedCategoryHint?.rawValue ?? "",
            sortIntent.rawValue
        ]
        return parts.joined(separator: "|")
    }
}

enum SearchPass: String, Hashable, Codable, Sendable {
    case exactTitle
    case ingredient
    case cuisine
    case category
    case discover
    case curatedFallback

    var scoreBoost: Int {
        switch self {
        case .exactTitle: return 30
        case .ingredient: return 20
        case .cuisine: return 14
        case .category: return 10
        case .discover: return 4
        case .curatedFallback: return 0
        }
    }

    var reason: SearchMatchReason {
        switch self {
        case .exactTitle: return .exactTitle
        case .ingredient: return .ingredient
        case .cuisine: return .cuisine
        case .category: return .category
        case .discover: return .discover
        case .curatedFallback: return .curatedFallback
        }
    }
}

enum SourceSearchMode: Hashable, Sendable {
    case discover
    case title(String)
    case ingredient(String)
    case cuisine(String)
    case category(String)

    var term: String? {
        switch self {
        case .discover:
            return nil
        case .title(let value), .ingredient(let value), .cuisine(let value), .category(let value):
            return value
        }
    }
}

struct SourceSearchRequest: Hashable, Sendable {
    let query: SearchQuery
    let mode: SourceSearchMode
    let pass: SearchPass
}

struct RecipeSourceMetadata: Hashable, Sendable {
    let id: String
    let displayName: String
    let trustTier: SearchSourceTrust
    let supportsTitleSearch: Bool
    let supportsIngredientSearch: Bool
    let supportsCuisineSearch: Bool
    let supportsCategorySearch: Bool
    let defaultEnabled: Bool
    let timeoutNanoseconds: UInt64
}

struct SourceSearchPayload: Sendable {
    let source: RecipeSourceMetadata
    let request: SourceSearchRequest
    let recipes: [Recipe]
}

enum SearchCoordinatorError: Error, Sendable {
    case timedOut
}
