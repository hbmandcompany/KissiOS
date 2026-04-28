import Foundation
import Combine

@MainActor
final class KissRepository: ObservableObject {
    @Published private(set) var sessions: [KissSession] = []

    private let generation: KissGenerationServiceProtocol

    init(generation: KissGenerationServiceProtocol) {
        self.generation = generation
    }

    func recentSessions(limit: Int = 12) -> [KissSession] {
        Array(sessions.sorted { $0.createdAt > $1.createdAt }.prefix(limit))
    }

    func session(id: UUID) -> KissSession? {
        sessions.first { $0.id == id }
    }

    func createDraftSession(style: KissStyle, context: ProfileContext, sourceImageCount: Int) -> KissSession {
        let session = KissSession(
            id: UUID(),
            createdAt: Date(),
            style: style,
            context: context,
            status: .draft,
            candidates: [],
            sourceImageCount: sourceImageCount
        )
        sessions.insert(session, at: 0)
        return session
    }

    func updateSession(_ session: KissSession) {
        guard let idx = sessions.firstIndex(where: { $0.id == session.id }) else { return }
        sessions[idx] = session
    }

    func updateContext(sessionID: UUID, context: ProfileContext) {
        guard var s = session(id: sessionID) else { return }
        s.context = context
        updateSession(s)
    }

    /// MARK: - Wire to real backend: POST /kiss/jobs → poll or WebSocket for progress
    func runProcessing(sessionID: UUID) async throws {
        guard var session = session(id: sessionID) else { return }
        session.status = .processing(progress: 0, message: "Starting…")
        updateSession(session)

        let stream = generation.runGenerationPipeline(
            sessionID: sessionID,
            style: session.style,
            context: session.context,
            sourceCount: session.sourceImageCount
        )

        for try await progress in stream {
            guard var s = self.session(id: sessionID) else { return }
            s.status = .processing(progress: progress.fraction, message: progress.message)
            updateSession(s)
        }

        guard var finalized = self.session(id: sessionID) else { return }
        let count = 12
        let candidates = generation.makeCandidates(
            sessionID: sessionID,
            style: finalized.style,
            context: finalized.context,
            count: count
        )
        finalized.candidates = candidates
        finalized.status = .selecting
        updateSession(finalized)
    }

    func updateCandidate(sessionID: UUID, candidate: KissCandidate) {
        guard var s = session(id: sessionID) else { return }
        if let i = s.candidates.firstIndex(where: { $0.id == candidate.id }) {
            s.candidates[i] = candidate
            updateSession(s)
        }
    }

    func setRankingPhase(sessionID: UUID) {
        guard var s = session(id: sessionID) else { return }
        s.status = .ranking
        updateSession(s)
    }

    func completeSession(sessionID: UUID, orderedCandidates: [KissCandidate]) {
        guard var s = session(id: sessionID) else { return }
        s.candidates = orderedCandidates.enumerated().map { index, candidate in
            var c = candidate
            c.sortOrder = index
            return c
        }
        s.status = .completed
        updateSession(s)
    }

    func seedDemoSessionsIfEmpty() {
        guard sessions.isEmpty else { return }
        let demoID = UUID()
        var demo = KissSession(
            id: demoID,
            createdAt: Date().addingTimeInterval(-86400 * 3),
            style: .studioPortrait,
            context: .dating,
            status: .completed,
            candidates: generation.makeCandidates(sessionID: demoID, style: .studioPortrait, context: .dating, count: 8),
            sourceImageCount: 3
        )
        sessions.append(demo)
    }
}
