import Foundation
import Observation

extension Notification.Name {
    static let authSessionDidInvalidate = Notification.Name("mahallemden.auth.session.didInvalidate")
}

@MainActor
@Observable
final class SessionStore {
    enum State: Equatable {
        case unauthenticated
        case authenticated(userId: String?)
    }

    private(set) var state: State = .unauthenticated
    private(set) var accessToken: String?
    private(set) var accessTokenExpiresAt: Date?
    private(set) var userId: String?

    var isAuthenticated: Bool {
        accessToken != nil
    }

    func apply(_ session: AuthSession) {
        accessToken = session.accessToken
        accessTokenExpiresAt = session.accessTokenExpiresAt
        userId = session.userId
        state = .authenticated(userId: session.userId)
    }

    func clear(notify: Bool) {
        let wasAuthenticated = isAuthenticated

        accessToken = nil
        accessTokenExpiresAt = nil
        userId = nil
        state = .unauthenticated

        if notify && wasAuthenticated {
            NotificationCenter.default.post(name: .authSessionDidInvalidate, object: nil)
        }
    }
}