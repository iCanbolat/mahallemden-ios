import SwiftUI

// MARK: - AppColors
// Semantic color tokens derived 1-to-1 from DESIGN.md (Local Vitality palette).
// Never use raw hex values in feature views — reference these tokens.
enum AppColors {

    // MARK: Primary — Terracotta
    static let primary                  = Color(ds: "#9c3e2d")
    static let onPrimary                = Color.white
    static let primaryContainer         = Color(ds: "#bc5543")
    static let onPrimaryContainer       = Color(ds: "#fffbff")
    static let inversePrimary           = Color(ds: "#ffb4a6")

    // MARK: Secondary — Slate Teal
    static let secondary                = Color(ds: "#4f6263")
    static let onSecondary              = Color.white
    static let secondaryContainer       = Color(ds: "#cfe4e4")
    static let onSecondaryContainer     = Color(ds: "#536667")

    // MARK: Tertiary — Warm Stone
    static let tertiary                 = Color(ds: "#5e5c54")
    static let onTertiary               = Color.white

    // MARK: Background
    static let background               = Color(ds: "#fff8f5")
    static let onBackground             = Color(ds: "#1e1b18")

    // MARK: Surface tones
    static let surface                  = Color(ds: "#fff8f5")
    static let surfaceDim               = Color(ds: "#e1d8d4")
    static let surfaceBright            = Color(ds: "#fff8f5")
    static let surfaceContainerLowest   = Color.white
    static let surfaceContainerLow      = Color(ds: "#fbf2ed")
    static let surfaceContainer         = Color(ds: "#f5ece7")
    static let surfaceContainerHigh     = Color(ds: "#efe6e2")
    static let surfaceContainerHighest  = Color(ds: "#e9e1dc")
    static let onSurface                = Color(ds: "#1e1b18")
    static let onSurfaceVariant         = Color(ds: "#56423e")
    static let inverseSurface           = Color(ds: "#34302c")
    static let inverseOnSurface         = Color(ds: "#f8efea")

    // MARK: Outline
    static let outline                  = Color(ds: "#89726d")
    static let outlineVariant           = Color(ds: "#dcc0bb")

    // MARK: Error
    static let error                    = Color(ds: "#ba1a1a")
    static let onError                  = Color.white
    static let errorContainer           = Color(ds: "#ffdad6")
    static let onErrorContainer         = Color(ds: "#93000a")

    // MARK: Semantic shortcuts
    static let textPrimary              = onSurface
    static let textSecondary            = onSurfaceVariant
    static let divider                  = outlineVariant
    static let skeletonBase             = surfaceContainerHigh
    static let skeletonShimmer          = surfaceContainerLow

    // MARK: Input (from DESIGN.md Components spec)
    // Input background: very light gray #F8F7F5
    static let inputBackground          = Color(ds: "#f8f7f5")
    // Border: Stone Gray #726E6A at rest, primary on focus
    static let inputBorder              = Color(ds: "#726e6a")
    static let inputFocusBorder         = primary
}

// MARK: - Hex initializer (package-internal)
extension Color {
    init(ds hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
