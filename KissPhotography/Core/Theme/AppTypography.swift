import SwiftUI
import UIKit

/// SF Pro for UI chrome; display/title use Playfair Display when bundled, else system serif (e.g. New York).
/// Add `PlayfairDisplay-*.ttf` under Resources and list them in Info.plist `UIAppFonts` to enable the custom face.
enum AppTypography {

    private static func playfairFontName(for weight: Font.Weight) -> String {
        switch weight {
        case .bold, .heavy, .black:
            return "PlayfairDisplay-Bold"
        case .semibold:
            return "PlayfairDisplay-SemiBold"
        case .medium:
            return "PlayfairDisplay-Medium"
        default:
            return "PlayfairDisplay-Regular"
        }
    }

    private static func customSerif(size: CGFloat, weight: Font.Weight) -> Font {
        var names = [playfairFontName(for: weight), "PlayfairDisplay-Bold", "PlayfairDisplay-Regular"]
        var seen = Set<String>()
        names = names.filter { seen.insert($0).inserted }
        for name in names where UIFont(name: name, size: size) != nil {
            return Font.custom(name, size: size, relativeTo: .body)
        }
        return .system(size: size, weight: weight, design: .serif)
    }

    static func display(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        customSerif(size: size, weight: weight)
    }

    static func title(_ size: CGFloat = 28, weight: Font.Weight = .semibold) -> Font {
        customSerif(size: size, weight: weight)
    }

    static func headline(_ size: CGFloat = 20, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func body(_ size: CGFloat = 17, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func caption(_ size: CGFloat = 13, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func mono(_ size: CGFloat = 12, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}
