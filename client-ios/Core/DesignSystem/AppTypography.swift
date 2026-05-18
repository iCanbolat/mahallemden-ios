import SwiftUI

// MARK: - AppTypography
// Type scale from DESIGN.md using Inter font family.
// Add Inter .ttf files to Resources/Fonts/ and declare them in Info.plist
// (UIAppFonts key). Font.custom() gracefully falls back to system font
// when the file is not yet registered, so previews work immediately.
enum AppTypography {
    static let displayXL:      Font = .custom("Inter-Bold",      fixedSize: 40)
    static let displayLG:      Font = .custom("Inter-SemiBold",  fixedSize: 32)
    static let headlineMD:     Font = .custom("Inter-SemiBold",  fixedSize: 24)
    static let headlineSM:     Font = .custom("Inter-SemiBold",  fixedSize: 20)
    static let headlineMobile: Font = .custom("Inter-SemiBold",  fixedSize: 28)
    static let bodyLG:         Font = .custom("Inter-Regular",   fixedSize: 18)
    static let bodyMD:         Font = .custom("Inter-Regular",   fixedSize: 16)
    static let bodySM:         Font = .custom("Inter-Regular",   fixedSize: 14)
    static let labelMD:        Font = .custom("Inter-SemiBold",  fixedSize: 12)

    // label-md has +0.05em tracking → 12 * 0.05 = 0.6 pt
    static let labelTracking: CGFloat = 0.6

    // MARK: - Expected font file names (add to Resources/Fonts/)
    // Inter-Regular.ttf
    // Inter-Medium.ttf
    // Inter-SemiBold.ttf
    // Inter-Bold.ttf
    // Download from: https://fonts.google.com/specimen/Inter
}

// MARK: - View modifier helpers
extension View {
    /// Applies label-md style: 12pt Inter SemiBold + 0.05em tracking.
    func appLabelStyle() -> some View {
        self
            .font(AppTypography.labelMD)
            .tracking(AppTypography.labelTracking)
    }
}
