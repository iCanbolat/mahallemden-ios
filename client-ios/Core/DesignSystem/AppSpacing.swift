import CoreFoundation

// MARK: - AppSpacing
// 8-point grid from DESIGN.md. Use these constants instead of magic numbers.
enum AppSpacing {
    static let unit:        CGFloat = 8
    static let xs:          CGFloat = 4   // stack-xs
    static let sm:          CGFloat = 8   // stack-sm
    static let md:          CGFloat = 16  // stack-md / gutter-mobile
    static let lg:          CGFloat = 24  // stack-lg
    static let xl:          CGFloat = 48  // stack-xl
    static let screenPad:   CGFloat = 20  // margin-mobile — outer page padding
}
