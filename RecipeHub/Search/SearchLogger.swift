import Foundation
import OSLog

struct SearchLogger: Sendable {
    private let logger = Logger(subsystem: "RecipeHub", category: "Search")

    func searchStarted(query: SearchQuery, sourceCount: Int) {
        logger.info(
            "Search started text='\(query.normalizedText, privacy: .public)' include=\(query.normalizedIncludedIngredients.joined(separator: ","), privacy: .public) exclude=\(query.normalizedExcludedIngredients.joined(separator: ","), privacy: .public) sources=\(sourceCount)"
        )
    }

    func sourceFinished(name: String, requestCount: Int, resultCount: Int, partial: Bool) {
        logger.info("Source \(name, privacy: .public) finished requests=\(requestCount) results=\(resultCount) partial=\(partial)")
    }

    func sourceFailed(name: String, error: Error) {
        logger.error("Source \(name, privacy: .public) failed: \(error.localizedDescription, privacy: .public)")
    }

    func searchCompleted(resultCount: Int, diagnostics: SearchDiagnostics) {
        logger.info(
            "Search completed results=\(resultCount) completedSources=\(diagnostics.completedSourceCount) partialSources=\(diagnostics.partialSources.joined(separator: ","), privacy: .public)"
        )
    }
}
