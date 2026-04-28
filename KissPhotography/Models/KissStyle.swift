import Foundation

enum KissStyle: String, CaseIterable, Identifiable {
    case goldenHour = "Golden Hour"
    case studioPortrait = "Studio Portrait"
    case casualVibes = "Casual Vibes"
    case dramaticLighting = "Dramatic Lighting"
    case professionalHeadshot = "Professional Headshot"
    case noirEditorial = "Noir Editorial"

    var id: String { rawValue }

    var blurb: String {
        switch self {
        case .goldenHour: return "Warm, romantic light that flatters skin tones."
        case .studioPortrait: return "Controlled highlights; magazine-ready polish."
        case .casualVibes: return "Effortless confidence — social-first energy."
        case .dramaticLighting: return "Sculpted shadows for high-impact presence."
        case .professionalHeadshot: return "Trust-forward clarity for career profiles."
        case .noirEditorial: return "Moody contrast; art-directed edge."
        }
    }
}
