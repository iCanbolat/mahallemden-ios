import SwiftUI

// MARK: - AppShadow
// Elevation model from DESIGN.md — tonal layers, never pure black.
struct AppShadowStyle {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

enum AppShadow {
    // Level 1 — cards / containers  (0px 4px 12px rgba(0,0,0,0.03))
    static let level1 = AppShadowStyle(
        color: Color.black.opacity(0.03),
        radius: 12,
        x: 0,
        y: 4
    )

    // Level 3 — modals / popovers (higher contrast)
    static let level3 = AppShadowStyle(
        color: Color.black.opacity(0.08),
        radius: 24,
        x: 0,
        y: 8
    )
}

// MARK: - View modifier
extension View {
    func appShadow(_ style: AppShadowStyle) -> some View {
        shadow(color: style.color, radius: style.radius, x: style.x, y: style.y)
    }

    func cardStyle() -> some View {
        self
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
            .appShadow(AppShadow.level1)
    }
}
