import SwiftUI

/// Kiss.photography — dark gothic luxury palette (single appearance; app forces dark).
enum AppColors {
    static let voidBlack = Color(red: 0.039, green: 0.039, blue: 0.039)      // #0A0A0A
    static let deepBlack = Color(red: 0.067, green: 0.067, blue: 0.067)     // #111111
    static let graphite = Color(red: 0.102, green: 0.102, blue: 0.102)      // #1A1A1A
    static let slate = Color(red: 0.133, green: 0.133, blue: 0.133)           // #222222
    static let steel = Color(red: 0.165, green: 0.165, blue: 0.165)         // #2A2A2A

    static let crimson = Color(red: 0.784, green: 0.063, blue: 0.180)       // #C8102E
    static let crimsonGlow = Color(red: 0.902, green: 0.224, blue: 0.224)   // #E63939

    static let silver = Color(red: 0.78, green: 0.78, blue: 0.80)
    static let silverMuted = Color(red: 0.55, green: 0.55, blue: 0.58)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.72)
    static let textTertiary = Color.white.opacity(0.45)

    static let gradientCrimson = LinearGradient(
        colors: [crimson, crimsonGlow.opacity(0.85)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let gradientLuxuryBackground = LinearGradient(
        colors: [
            voidBlack,
            deepBlack,
            graphite.opacity(0.95)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let vignette = RadialGradient(
        colors: [.clear, Color.black.opacity(0.55)],
        center: .center,
        startRadius: 80,
        endRadius: 420
    )
}
