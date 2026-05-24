import Foundation

struct SearchPlanner: Sendable {
    private let normalizer = SearchNormalizer.shared

    func requests(for metadata: RecipeSourceMetadata, query: SearchQuery) -> [SourceSearchRequest] {
        var requests: [SourceSearchRequest] = []
        let normalizedText = query.normalizedText

        if metadata.supportsTitleSearch, !normalizedText.isEmpty {
            requests.append(SourceSearchRequest(query: query, mode: .title(normalizedText), pass: .exactTitle))
        }

        let ingredientTerms = ingredientTerms(for: query)
        if metadata.supportsIngredientSearch {
            for ingredient in ingredientTerms {
                requests.append(SourceSearchRequest(query: query, mode: .ingredient(ingredient), pass: .ingredient))
            }
        }

        if metadata.supportsCuisineSearch, let cuisine = query.resolvedCuisineHint {
            requests.append(SourceSearchRequest(query: query, mode: .cuisine(cuisine), pass: .cuisine))
        }

        if metadata.supportsCategorySearch, let category = query.resolvedCategoryHint {
            requests.append(SourceSearchRequest(query: query, mode: .category(category.rawValue), pass: .category))
        }

        if requests.isEmpty {
            let pass: SearchPass = metadata.trustTier == .fallback ? .curatedFallback : .discover
            requests.append(SourceSearchRequest(query: query, mode: .discover, pass: pass))
        } else if metadata.trustTier == .fallback {
            requests = requests.map { request in
                let pass: SearchPass = .curatedFallback
                return SourceSearchRequest(query: request.query, mode: request.mode, pass: pass)
            }
        }

        return deduplicated(requests)
    }

    func zeroResultSuggestions(for query: SearchQuery) -> [SearchSuggestion] {
        normalizer.suggestions(for: query)
    }

    private func ingredientTerms(for query: SearchQuery) -> [String] {
        var terms = query.normalizedIncludedIngredients

        if terms.isEmpty, !query.normalizedText.isEmpty, query.resolvedCuisineHint == nil, query.resolvedCategoryHint == nil {
            let tokens = query.normalizedText.split(separator: " ").map(String.init)
            if tokens.count <= 3 {
                terms.append(query.normalizedText)
            }
        }

        var seen = Set<String>()
        return terms.filter { seen.insert($0).inserted }
    }

    private func deduplicated(_ requests: [SourceSearchRequest]) -> [SourceSearchRequest] {
        var seen = Set<SourceSearchRequest>()
        return requests.filter { request in
            seen.insert(request).inserted
        }
    }
}
