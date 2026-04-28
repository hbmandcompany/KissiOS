import Foundation

/// Simulates FLUX-style inference, identity embedding, and ranking — replace with real pipeline.
protocol KissGenerationServiceProtocol: Sendable {
    func runGenerationPipeline(
        sessionID: UUID,
        style: KissStyle,
        context: ProfileContext,
        sourceCount: Int
    ) -> AsyncThrowingStream<GenerationProgress, Error>

    func makeCandidates(sessionID: UUID, style: KissStyle, context: ProfileContext, count: Int) -> [KissCandidate]
}

struct GenerationProgress: Equatable {
    var fraction: Double
    var message: String
}

final class MockKissGenerationService: KissGenerationServiceProtocol, @unchecked Sendable {

    func runGenerationPipeline(
        sessionID: UUID,
        style: KissStyle,
        context: ProfileContext,
        sourceCount: Int
    ) -> AsyncThrowingStream<GenerationProgress, Error> {
        AsyncThrowingStream { continuation in
            Task {
                let steps: [(Double, String)] = [
                    (0.08, "Analyzing identity…"),
                    (0.22, "Embedding facial geometry…"),
                    (0.42, "Generating optimal versions…"),
                    (0.68, "Applying \(style.rawValue) treatment…"),
                    (0.86, "Ranking candidates for \(context.rawValue)…"),
                    (1.0, "Curating your Kiss set…")
                ]
                for (value, message) in steps {
                    try await Task.sleep(nanoseconds: 650_000_000)
                    continuation.yield(GenerationProgress(fraction: value, message: message))
                }
                continuation.finish()
            }
        }
    }

    func makeCandidates(sessionID: UUID, style: KissStyle, context: ProfileContext, count: Int) -> [KissCandidate] {
        let reasons = [
            "Strong jawline read; high trust signal for \(context.rawValue).",
            "Eye contact vector aligns with top-decile engagement in mock data.",
            "Lighting separation matches \(style.rawValue) aesthetic priors.",
            "Micro-expression reads confident without stiffness.",
            "Background simplicity boosts subject salience on small screens.",
            "Color harmony scores in the top band for scroll-stopping feeds."
        ]

        return (0..<count).map { index in
            let seed = abs(sessionID.hashValue ^ index.hashValue)
            // Placeholder CDN — production: returned signed URLs from Kiss inference service
            let url = URL(string: "https://picsum.photos/seed/kiss\(seed)/\(480 + index % 3 * 20)/\(640 + index % 2 * 16)")!
            return KissCandidate(
                id: UUID(),
                imageURL: url,
                identityMatchPercent: 88 + (seed % 10),
                aestheticScore: 76 + (seed % 18),
                predictedEngagement: 71 + (seed % 22),
                rankReason: reasons[index % reasons.count],
                isFavorite: index < 4,
                isRejected: false,
                sortOrder: index
            )
        }
        .sorted { $0.aestheticScore + $0.predictedEngagement > $1.aestheticScore + $1.predictedEngagement }
        .enumerated()
        .map { idx, c in
            var copy = c
            copy.sortOrder = idx
            return copy
        }
    }
}
