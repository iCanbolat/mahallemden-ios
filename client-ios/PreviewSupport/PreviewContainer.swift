import SwiftUI

// MARK: - PreviewContainer
// Wraps preview content with the app's standard theme environment.
// Usage: #Preview { PreviewContainer { MyView() } }
struct PreviewContainer<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .tint(AppColors.primary)
            .preferredColorScheme(.light)
    }
}
