import Foundation

struct SearchRanker: Sendable {
    private let normalizer = SearchNormalizer.shared

    func rank(payloads: [SourceSearchPayload], query: SearchQuery) -> [Recipe] {
        var merged: [String: (recipe: Recipe, score: Int)] = [:]

        for payload in payloads {
            for recipe in payload.recipes {
                guard !normalizer.recipe(recipe, matchesExcludedIngredients: query.normalizedExcludedIngredients) else {
                    continue
                }

                let enriched = enrich(recipe: recipe, payload: payload, query: query)
                let key = normalizer.normalizedTitleKey(enriched.title)
                let score = score(for: enriched, request: payload.request, query: query)

                if let existing = merged[key] {
                    merged[key] = merge(existing: existing, incoming: enriched, score: score)
                } else {
                    merged[key] = (enriched, score)
                }
            }
        }

        return merged.values
            .sorted { lhs, rhs in
                if lhs.score == rhs.score {
                    return lhs.recipe.title < rhs.recipe.title
                }
                return lhs.score > rhs.score
            }
            .map(\.recipe)
    }

    private func enrich(recipe: Recipe, payload: SourceSearchPayload, query: SearchQuery) -> Recipe {
        var enriched = recipe
        let sourceName = payload.source.displayName
        let searchTerm = payload.request.mode.term

        enriched.sourceAPI = sourceName
        enriched.sourceNames = [sourceName]
        enriched.sourceTrust = payload.source.trustTier
        enriched.matchReasons = [payload.request.pass.reason]
        enriched.matchedTerms = searchTerm.map { [$0] } ?? []

        if payload.request.pass == .ingredient {
            let matchedTerms = query.normalizedIncludedIngredients.filter { normalizer.recipe(recipe, matches: $0) }
            enriched.matchedTerms = matchedTerms.isEmpty ? enriched.matchedTerms : matchedTerms
        }

        if payload.request.pass == .exactTitle, normalizer.normalizedTitleKey(recipe.title) == query.normalizedText {
            enriched.confidence = max(enriched.confidence, 88)
        }

        return enriched
    }

    private func merge(existing: (recipe: Recipe, score: Int), incoming: Recipe, score: Int) -> (recipe: Recipe, score: Int) {
        var merged = existing.recipe

        if merged.author == nil { merged.author = incoming.author }
        if merged.cuisine == nil || merged.cuisine?.isEmpty == true { merged.cuisine = incoming.cuisine }
        if merged.ingredients.isEmpty { merged.ingredients = incoming.ingredients }
        if merged.instructions.isEmpty { merged.instructions = incoming.instructions }
        if merged.calories == nil { merged.calories = incoming.calories }
        if merged.protein == nil { merged.protein = incoming.protein }
        if merged.fat == nil { merged.fat = incoming.fat }
        if merged.carbs == nil { merged.carbs = incoming.carbs }
        if merged.servings == nil { merged.servings = incoming.servings }
        if merged.imageURL == nil { merged.imageURL = incoming.imageURL }
        if merged.sourceURL == nil { merged.sourceURL = incoming.sourceURL }

        merged.sourceNames = Array(Set(merged.sourceNames + incoming.sourceNames)).sorted()
        merged.sourceAPI = merged.sourceNames.joined(separator: " + ")
        merged.tags = Array(Set(merged.tags + incoming.tags)).sorted()
        merged.matchReasons = Array(Set(merged.matchReasons + incoming.matchReasons))
        merged.matchedTerms = Array(Set(merged.matchedTerms + incoming.matchedTerms)).sorted()
        merged.sourceTrust = bestTrust(merged.sourceTrust, incoming.sourceTrust)
        merged.confidence = min(100, max(max(merged.confidence, incoming.confidence), 45 + (merged.sourceNames.count * 12)))

        return (merged, max(existing.score, score) + (merged.sourceNames.count * 6))
    }

    private func score(for recipe: Recipe, request: SourceSearchRequest, query: SearchQuery) -> Int {
        var score = recipe.confidence
        score += recipe.sourceTrust.rankBoost
        score += request.pass.scoreBoost

        if request.pass == .exactTitle, normalizer.normalizedTitleKey(recipe.title) == query.normalizedText {
            score += 30
        } else if !query.normalizedText.isEmpty, normalizer.normalizeFreeText(recipe.title).contains(query.normalizedText) {
            score += 12
        }

        let ingredientMatches = query.normalizedIncludedIngredients.filter { normalizer.recipe(recipe, matches: $0) }
        score += ingredientMatches.count * 8

        if let cuisine = query.resolvedCuisineHint, normalizer.normalizeFreeText(recipe.cuisine ?? "") == normalizer.normalizeFreeText(cuisine) {
            score += 10
        }

        if let category = query.resolvedCategoryHint, recipe.category == category {
            score += 8
        }

        return score
    }

    private func bestTrust(_ lhs: SearchSourceTrust, _ rhs: SearchSourceTrust) -> SearchSourceTrust {
        lhs.rankBoost >= rhs.rankBoost ? lhs : rhs
    }
}
