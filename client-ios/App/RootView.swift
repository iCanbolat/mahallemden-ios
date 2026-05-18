import SwiftUI

// MARK: - RootView
// Observes RootCoordinator.route and renders the corresponding flow.
// Transitions are animated at the coordinator level (withAnimation in bootstrap/transitions).
struct RootView: View {
    @Environment(RootCoordinator.self) private var coordinator

    var body: some View {
        Group {
            switch coordinator.route {
            case .splash:
                SplashView()
            case .onboarding:
                OnboardingFlowView()
            case .auth:
                AuthFlowView()
            case .main:
                MainTabView()
            }
        }
    }
}
