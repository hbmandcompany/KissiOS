import Foundation

struct KissCandidate: Identifiable, Equatable, Hashable {
    var id: UUID
    /// Placeholder imagery — replace with CDN URLs from Kiss inference API.
    var imageURL: URL
    var identityMatchPercent: Int
    var aestheticScore: Int
    var predictedEngagement: Int
    var rankReason: String
    var isFavorite: Bool
    var isRejected: Bool
    var sortOrder: Int
}
