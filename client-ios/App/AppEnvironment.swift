import Foundation

// MARK: - AppEnvironment
// Compile-time environment selection. Extended in Batch 03 with networking defaults.
enum AppEnvironment {
    case mock
    case staging
    case production

    /// Resolved once at launch from xcconfig SWIFT_ACTIVE_COMPILATION_CONDITIONS.
    static let current: AppEnvironment = {
        #if STAGING
        return .staging
        #elseif DEBUG
        return .mock        // Dev always starts mock-first
        #else
        return .production
        #endif
    }()

    var displayName: String {
        switch self {
        case .mock:        return "Mock"
        case .staging:     return "Staging"
        case .production:  return "Production"
        }
    }

    var baseURL: URL {
        switch self {
        case .mock:        return URL(string: "https://mock.mahallemden.local")!
        case .staging:     return URL(string: "https://api-staging.mahallemden.com")!
        case .production:  return URL(string: "https://api.mahallemden.com")!
        }
    }

    var usesMockTransport: Bool {
        self == .mock
    }

    var networkLoggingEnabled: Bool {
        self != .production
    }
}
