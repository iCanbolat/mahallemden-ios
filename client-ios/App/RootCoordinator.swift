import SwiftUI
import Observation

// MARK: - AppRoute
// The four top-level states the app can be in at any given time.
enum AppRoute: Equatable {
    case splash
    case onboarding
    case auth
    case main
}

// MARK: - RootCoordinator
// Owns the session state machine and drives top-level navigation.
// Batch 04 will inject AuthManager here to replace the UserDefaults stubs.
@Observable
final class RootCoordinator {

    var route: AppRoute = .splash

    let container: AppContainer

    private enum Keys {
        static let onboardingSeen    = "mahallemden.onboardingSeen"
        static let debugAuthVerified = "mahallemden.debug.authVerified"
    }

    init(container: AppContainer = AppContainer()) {
        self.container = container
    }

    // MARK: Bootstrap
    // Called by SplashView on appear. Simulates async work (session restore,
    // remote config fetch, etc.). Replace body with real AuthManager call in Batch 04.
    @MainActor
    func bootstrap() async {
        // Simulate bootstrap latency — remove once real async work is in place.
        try? await Task.sleep(for: .milliseconds(900))

        let onboardingSeen = UserDefaults.standard.bool(forKey: Keys.onboardingSeen)

        // Batch 04: replace with AuthManager.shared.restoreSession()
        let isAuthenticated: Bool = {
            #if DEBUG
            return UserDefaults.standard.bool(forKey: Keys.debugAuthVerified)
            #else
            return false
            #endif
        }()

        withAnimation(.easeInOut(duration: 0.35)) {
            if isAuthenticated {
                route = .main
            } else if !onboardingSeen {
                route = .onboarding
            } else {
                route = .auth
            }
        }
    }

    // MARK: Transitions
    @MainActor
    func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: Keys.onboardingSeen)
        withAnimation(.easeInOut(duration: 0.35)) { route = .auth }
    }

    @MainActor
    func completeAuth() {
        #if DEBUG
        UserDefaults.standard.set(true, forKey: Keys.debugAuthVerified)
        #endif
        withAnimation(.easeInOut(duration: 0.35)) { route = .main }
    }

    @MainActor
    func signOut() {
        #if DEBUG
        UserDefaults.standard.set(false, forKey: Keys.debugAuthVerified)
        #endif
        withAnimation(.easeInOut(duration: 0.35)) { route = .auth }
    }

    // MARK: Debug helpers
    #if DEBUG
    @MainActor
    func resetToOnboarding() {
        UserDefaults.standard.set(false, forKey: Keys.onboardingSeen)
        UserDefaults.standard.set(false, forKey: Keys.debugAuthVerified)
        route = .splash
        Task { await bootstrap() }
    }
    #endif
}
