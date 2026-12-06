import AppKit
import SwiftUI

enum Theme {
    static let cyan = Color(red: 0.35, green: 0.86, blue: 1.00)
    static let blue = Color(red: 0.38, green: 0.52, blue: 1.00)
    static let violet = Color(red: 0.66, green: 0.42, blue: 1.00)
    static let pink = Color(red: 0.98, green: 0.42, blue: 0.72)
    static let orange = Color(red: 1.00, green: 0.62, blue: 0.25)
    static let gold = Color(red: 1.00, green: 0.82, blue: 0.35)

    static let coolAngular = AngularGradient(
        colors: [cyan, blue, violet, pink, cyan],
        center: .center
    )
    static let warmAngular = AngularGradient(
        colors: [gold, orange, pink, orange, gold],
        center: .center
    )
    static let coolLinear = LinearGradient(
        colors: [blue, violet],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let warmLinear = LinearGradient(
        colors: [orange, pink],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

/// The look of the floating card. Persisted as `appearance` in UserDefaults.
enum AppTheme: String, CaseIterable, Identifiable {
    /// Frosted, translucent card that blurs whatever is behind it (the original look).
    case glass
    /// Solid, opaque dark card.
    case dark
    /// Solid, opaque light card.
    case light

    var id: String { rawValue }

    var title: String {
        switch self {
        case .glass: return "Glass"
        case .dark: return "Dark"
        case .light: return "Light"
        }
    }

    var colorScheme: ColorScheme { self == .light ? .light : .dark }

    var palette: Palette { self == .light ? .light : .dark }

    /// Top-to-bottom fill for the solid themes (nil for Glass).
    var solidFill: (top: NSColor, bottom: NSColor)? {
        switch self {
        case .glass:
            return nil
        case .dark:
            return (NSColor(srgbRed: 0.15, green: 0.15, blue: 0.18, alpha: 1),
                    NSColor(srgbRed: 0.10, green: 0.10, blue: 0.125, alpha: 1))
        case .light:
            return (NSColor(srgbRed: 0.97, green: 0.97, blue: 0.98, alpha: 1),
                    NSColor(srgbRed: 0.925, green: 0.925, blue: 0.95, alpha: 1))
        }
    }
}

/// Foreground and control colours that need to flip between dark and light cards.
/// The accent gradients (ring, Start button) are shared by every theme.
struct Palette {
    var primary: Color
    var icon: Color
    var chipText: Color
    var chipTextSelected: Color
    var chipFill: Color
    var chipFillSelected: Color
    var controlFill: Color
    var controlStroke: Color
    var ringTrack: Color
    var border: Color

    static let dark = Palette(
        primary: .white,
        icon: .white.opacity(0.8),
        chipText: .white.opacity(0.75),
        chipTextSelected: .white,
        chipFill: .white.opacity(0.07),
        chipFillSelected: .white.opacity(0.24),
        controlFill: .white.opacity(0.1),
        controlStroke: .white.opacity(0.12),
        ringTrack: .white.opacity(0.08),
        border: .white.opacity(0.12)
    )

    static let light = Palette(
        primary: Color(white: 0.1),
        icon: .black.opacity(0.6),
        chipText: .black.opacity(0.6),
        chipTextSelected: .black.opacity(0.88),
        chipFill: .black.opacity(0.06),
        chipFillSelected: .black.opacity(0.14),
        controlFill: .black.opacity(0.06),
        controlStroke: .black.opacity(0.08),
        ringTrack: .black.opacity(0.08),
        border: .black.opacity(0.08)
    )
}

private struct PaletteKey: EnvironmentKey {
    static let defaultValue = Palette.dark
}

extension EnvironmentValues {
    var palette: Palette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}
