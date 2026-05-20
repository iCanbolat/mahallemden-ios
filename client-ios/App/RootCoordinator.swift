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
    @ObservationIgnored private var authSessionInvalidatedObserver: NSObjectProtocol?

    private enum Keys {
        static let onboardingSeen = "mahallemden.onboardingSeen"
    }

    init(container: AppContainer = AppContainer()) {
        self.container = container
        observeAuthSessionInvalidation()
    }

    deinit {
        if let authSessionInvalidatedObserver {
            NotificationCenter.default.removeObserver(authSessionInvalidatedObserver)
        }
    }

    // MARK: Bootstrap
    // Called by SplashView on appear. Simulates async work (session restore,
    // remote config fetch, etc.). Replace body with real AuthManager call in Batch 04.
    @MainActor
    func bootstrap() async {
        try? await Task.sleep(for: .milliseconds(650))

        let onboardingSeen = UserDefaults.standard.bool(forKey: Keys.onboardingSeen)
        let isAuthenticated = await container.authManager.restoreSession()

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
        withAnimation(.easeInOut(duration: 0.35)) { route = .main }
    }

    /// Advances to the main app without establishing an auth session.
    /// Used when the user explicitly chooses to browse as a guest.
    @MainActor
    func continueAsGuest() {
        UserDefaults.standard.set(true, forKey: Keys.onboardingSeen)
        withAnimation(.easeInOut(duration: 0.35)) { route = .main }
    }

    @MainActor
    func loginForDevelopment() async throws {
        try await container.authManager.login(phoneNumber: "+905550000000", otp: "1234")
        completeAuth()
    }

    @MainActor
    func signOut() {
        Task {
            await container.authManager.logout()
        }
    }

    // MARK: Debug helpers
    #if DEBUG
    @MainActor
    func resetToOnboarding() {
        UserDefaults.standard.set(false, forKey: Keys.onboardingSeen)
        Task {
            await container.authManager.resetForDebug()
            await MainActor.run {
                route = .splash
            }
            await bootstrap()
        }
    }
    #endif

    private func observeAuthSessionInvalidation() {
        authSessionInvalidatedObserver = NotificationCenter.default.addObserver(
            forName: .authSessionDidInvalidate,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self else {
                return
            }

            withAnimation(.easeInOut(duration: 0.25)) {
                self.route = .auth
            }
        }
    }
}
