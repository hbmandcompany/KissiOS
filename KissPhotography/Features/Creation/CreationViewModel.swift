import Foundation
import PhotosUI
import Combine

@MainActor
final class CreationViewModel: ObservableObject {
    enum Step: Hashable {
        case upload
        case processing
        case candidates
        case ranking
    }

    private let maxReferences = 8

    @Published var step: Step = .upload
    @Published var sessionID: UUID?
    @Published var selectedItems: [PhotosPickerItem] = []
    /// Images accepted via drag-and-drop (count only for mock pipeline until uploads are wired).
    @Published private(set) var droppedImageCount: Int = 0
    @Published var selectedStyle: KissStyle = .studioPortrait
    @Published var selectedContext: ProfileContext = .dating
    @Published var errorMessage: String?

    private var kiss: KissRepository?
    private var auth: AuthRepository?

    var combinedReferenceCount: Int {
        min(maxReferences, selectedItems.count + droppedImageCount)
    }

    var hasReferences: Bool {
        combinedReferenceCount > 0
    }

    func registerDroppedImages(_ count: Int) {
        guard count > 0 else { return }
        let room = max(0, maxReferences - selectedItems.count - droppedImageCount)
        let add = min(count, room)
        guard add > 0 else { return }
        droppedImageCount += add
    }

    func clampDroppedAfterPickerChange() {
        let maxDrop = max(0, maxReferences - selectedItems.count)
        droppedImageCount = min(droppedImageCount, maxDrop)
    }

    func configure(kiss: KissRepository, auth: AuthRepository, resume: UUID?) {
        self.kiss = kiss
        self.auth = auth

        guard let resume, let session = kiss.session(id: resume) else { return }
        sessionID = resume
        switch session.status {
        case .ranking:
            step = .ranking
        case .selecting:
            step = .candidates
        case .processing:
            step = .processing
        default:
            break
        }
    }

    var sourceImageCount: Int {
        max(1, combinedReferenceCount)
    }

    func startGeneration() async {
        guard let kiss else { return }
        errorMessage = nil
        let session = kiss.createDraftSession(
            style: selectedStyle,
            context: selectedContext,
            sourceImageCount: sourceImageCount
        )
        sessionID = session.id
        step = .processing

        do {
            try await kiss.runProcessing(sessionID: session.id)
            if kiss.session(id: session.id) != nil {
                step = .candidates
            }
            auth?.applyMockCreditConsumption()
        } catch {
            errorMessage = error.localizedDescription
            step = .upload
        }
    }

    func toggleFavorite(candidateID: UUID) {
        guard let kiss, let sessionID else { return }
        guard var session = kiss.session(id: sessionID),
              let idx = session.candidates.firstIndex(where: { $0.id == candidateID }) else { return }
        var c = session.candidates[idx]
        c.isFavorite.toggle()
        if c.isFavorite { c.isRejected = false }
        kiss.updateCandidate(sessionID: sessionID, candidate: c)
    }

    func reject(candidateID: UUID) {
        guard let kiss, let sessionID else { return }
        guard var session = kiss.session(id: sessionID),
              let idx = session.candidates.firstIndex(where: { $0.id == candidateID }) else { return }
        var c = session.candidates[idx]
        c.isRejected.toggle()
        if c.isRejected { c.isFavorite = false }
        kiss.updateCandidate(sessionID: sessionID, candidate: c)
    }

    func goToRanking() {
        guard let kiss, let sessionID else { return }
        kiss.setRankingPhase(sessionID: sessionID)
        step = .ranking
    }

    func syncProcessingIfNeeded(with kiss: KissRepository) {
        guard step == .processing, let sessionID else { return }
        if let s = kiss.session(id: sessionID), case .selecting = s.status {
            step = .candidates
        }
    }
}
