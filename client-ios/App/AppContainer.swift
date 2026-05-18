import Observation

// MARK: - AppContainer
// Dependency injection root. Long-lived service instances live here.
// Extend with APIClient, AuthManager, CartStore, etc. as each batch adds them.
@Observable
final class AppContainer {
    let environment: AppEnvironment
    @ObservationIgnored let apiClient: APIClient

    // Batch 04 will add: let authManager: AuthManager
    // Batch 09 will add: let cartStore: CartStore

    init(environment: AppEnvironment = .current) {
        self.environment = environment

        let transport: any NetworkTransport
        if environment.usesMockTransport {
            transport = MockTransport()
        } else {
            transport = URLSessionTransport()
        }

        self.apiClient = APIClient(
            baseURL: environment.baseURL,
            transport: transport,
            middlewares: [LoggingMiddleware(isEnabled: environment.networkLoggingEnabled)]
        )
    }
}
