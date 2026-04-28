import Foundation

enum KissSessionStatus: Equatable {
    case draft
    case processing(progress: Double, message: String)
    case selecting
    case ranking
    case completed
}

struct KissSession: Identifiable, Equatable {
    var id: UUID
    var createdAt: Date
    var style: KissStyle
    var context: ProfileContext
    var status: KissSessionStatus
    var candidates: [KissCandidate]
    var sourceImageCount: Int

    var orderedFavorites: [KissCandidate] {
        candidates
            .filter { $0.isFavorite && !$0.isRejected }
            .sorted { $0.sortOrder < $1.sortOrder }
    }
}
