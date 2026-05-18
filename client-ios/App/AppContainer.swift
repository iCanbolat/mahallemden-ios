import Observation

// MARK: - AppContainer
// Dependency injection root. Long-lived service instances live here.
// Extend with APIClient, AuthManager, CartStore, etc. as each batch adds them.
@Observable
final class AppContainer {
    let environment: AppEnvironment
    @ObservationIgnored let sessionStore: SessionStore
    @ObservationIgnored let authManager: AuthManager
    @ObservationIgnored let apiClient: APIClient

    // Batch 09 will add: let cartStore: CartStore

    init(environment: AppEnvironment = .current) {
        self.environment = environment

        let transport: any NetworkTransport
        if environment.usesMockTransport {
            transport = MockTransport(responses: MockAuthFixtures.responses)
        } else {
            transport = URLSessionTransport()
        }

        let loggingMiddleware = LoggingMiddleware(isEnabled: environment.networkLoggingEnabled)
        let authAPIClient = APIClient(
            baseURL: environment.baseURL,
            transport: transport,
            middlewares: [loggingMiddleware]
        )

        let sessionStore = SessionStore()
        let authManager = AuthManager(
            apiClient: authAPIClient,
            tokenStore: KeychainTokenStore(),
            sessionStore: sessionStore
        )

        self.sessionStore = sessionStore
        self.authManager = authManager

        self.apiClient = APIClient(
            baseURL: environment.baseURL,
            transport: transport,
            middlewares: [
                AuthMiddleware(authManager: authManager),
                RefreshTokenMiddleware(authManager: authManager),
                loggingMiddleware
            ]
        )
    }
}
