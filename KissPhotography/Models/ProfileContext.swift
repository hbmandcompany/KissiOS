import Foundation

enum ProfileContext: String, CaseIterable, Identifiable {
    case dating = "Dating"
    case linkedIn = "LinkedIn"
    case instagram = "Instagram"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .dating: return "Optimize for warmth, approachability, and spark."
        case .linkedIn: return "Authority, clarity, and professional polish."
        case .instagram: return "Scroll-stopping contrast and aesthetic cohesion."
        }
    }
}
