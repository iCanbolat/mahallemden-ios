import CoreFoundation

// MARK: - AppRadius
// "Rounded-Eight" shape language from DESIGN.md. All radii in points.
enum AppRadius {
    static let sm:   CGFloat = 4     // 0.25rem — tags, badges
    static let base: CGFloat = 8     // 0.5rem  — buttons, inputs (default)
    static let md:   CGFloat = 12    // 0.75rem
    static let lg:   CGFloat = 16    // 1rem    — cards, containers
    static let xl:   CGFloat = 24    // 1.5rem  — sheets, modals
    static let full: CGFloat = 9999  // pill / capsule
}
