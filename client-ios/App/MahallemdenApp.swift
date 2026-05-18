import SwiftUI

@main
struct MahallemdenApp: App {
    @State private var coordinator = RootCoordinator()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(coordinator)
                .tint(AppColors.primary)
                .preferredColorScheme(.light)
        }
    }
}