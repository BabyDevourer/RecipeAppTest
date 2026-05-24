import Foundation

protocol RecipeSource: Sendable {
    var metadata: RecipeSourceMetadata { get }
    func search(request: SourceSearchRequest) async throws -> [Recipe]
}

struct SearchCoordinator: Sendable {
    private let sources: [any RecipeSource]
    private let planner: SearchPlanner
    private let ranker: SearchRanker
    private let logger: SearchLogger

    init(
        sources: [any RecipeSource],
        planner: SearchPlanner = SearchPlanner(),
        ranker: SearchRanker = SearchRanker(),
        logger: SearchLogger = SearchLogger()
    ) {
        self.sources = sources.filter { $0.metadata.defaultEnabled }
        self.planner = planner
        self.ranker = ranker
        self.logger = logger
    }

    func execute(_ query: SearchQuery) async -> SearchExecutionResult {
        logger.searchStarted(query: query, sourceCount: sources.count)

        var diagnostics = SearchDiagnostics(searchedSources: sources.map { $0.metadata.displayName })
        var payloads: [SourceSearchPayload] = []

        await withTaskGroup(of: SourceRunOutcome.self) { group in
            for source in sources {
                group.addTask {
                    await runSource(source, query: query)
                }
            }

            for await outcome in group {
                if outcome.completed {
                    diagnostics.completedSources.append(outcome.name)
                }
                if outcome.partial {
                    diagnostics.partialSources.append(outcome.name)
                }
                if outcome.failed {
                    diagnostics.failedSources.append(outcome.name)
                }
                payloads.append(contentsOf: outcome.payloads)
            }
        }

        let ranked = ranker.rank(payloads: payloads, query: query)

        if ranked.isEmpty {
            diagnostics.zeroResultSuggestions = planner.zeroResultSuggestions(for: query)
        }

        diagnostics.completedSources = Array(Set(diagnostics.completedSources)).sorted()
        diagnostics.partialSources = Array(Set(diagnostics.partialSources)).sorted()
        diagnostics.failedSources = Array(Set(diagnostics.failedSources)).sorted()

        logger.searchCompleted(resultCount: ranked.count, diagnostics: diagnostics)
        return SearchExecutionResult(recipes: ranked, diagnostics: diagnostics)
    }

    private func runSource(_ source: any RecipeSource, query: SearchQuery) async -> SourceRunOutcome {
        let requests = planner.requests(for: source.metadata, query: query)
        var payloads: [SourceSearchPayload] = []
        var partial = false
        var completed = false

        for request in requests {
            do {
                let recipes = try await runWithTimeout(
                    nanoseconds: source.metadata.timeoutNanoseconds,
                    operation: {
                        try await source.search(request: request)
                    }
                )
                payloads.append(SourceSearchPayload(source: source.metadata, request: request, recipes: recipes))
                completed = true
            } catch {
                partial = true
                logger.sourceFailed(name: source.metadata.displayName, error: error)
            }
        }

        let failed = !completed && partial
        logger.sourceFinished(
            name: source.metadata.displayName,
            requestCount: requests.count,
            resultCount: payloads.reduce(0) { $0 + $1.recipes.count },
            partial: partial
        )
        return SourceRunOutcome(
            name: source.metadata.displayName,
            payloads: payloads,
            completed: completed,
            partial: partial,
            failed: failed
        )
    }

    private func runWithTimeout<T: Sendable>(
        nanoseconds: UInt64,
        operation: @escaping @Sendable () async throws -> T
    ) async throws -> T {
        try await withThrowingTaskGroup(of: T.self) { group in
            group.addTask {
                try await operation()
            }
            group.addTask {
                try await Task.sleep(nanoseconds: nanoseconds)
                throw SearchCoordinatorError.timedOut
            }

            let result = try await group.next()!
            group.cancelAll()
            return result
        }
    }
}

private struct SourceRunOutcome: Sendable {
    let name: String
    let payloads: [SourceSearchPayload]
    let completed: Bool
    let partial: Bool
    let failed: Bool
}
