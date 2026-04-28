import Foundation

struct UserProfile: Identifiable, Equatable {
    var id: UUID
    var email: String
    var displayName: String
    var creditsRemaining: Int
    var photosGenerated: Int
    var profileScore: Int // 0–100 synthetic score from mock ranking engine
    var subscriptionTier: SubscriptionTier
}

enum SubscriptionTier: String, CaseIterable, Identifiable {
    case free
    case pro
    case elite

    var id: String { rawValue }

    var title: String {
        switch self {
        case .free: return "Explorer"
        case .pro: return "Pro"
        case .elite: return "Elite"
        }
    }
}
