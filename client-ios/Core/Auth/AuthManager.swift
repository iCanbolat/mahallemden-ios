import Foundation
import Observation

enum AuthError: LocalizedError {
    case missingRefreshToken

    var errorDescription: String? {
        switch self {
        case .missingRefreshToken:
            return "Oturum yenileme anahtari bulunamadi."
        }
    }
}

@MainActor
@Observable
final class AuthManager {
    @ObservationIgnored private let apiClient: APIClient
    @ObservationIgnored private let tokenStore: any TokenStore
    @ObservationIgnored private let refreshCoordinator: TokenRefreshCoordinator

    let sessionStore: SessionStore

    init(
        apiClient: APIClient,
        tokenStore: any TokenStore = KeychainTokenStore(),
        sessionStore: SessionStore,
        refreshCoordinator: TokenRefreshCoordinator = TokenRefreshCoordinator()
    ) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
        self.sessionStore = sessionStore
        self.refreshCoordinator = refreshCoordinator
    }

    func restoreSession() async -> Bool {
        do {
            guard let refreshToken = try tokenStore.readRefreshToken(), !refreshToken.isEmpty else {
                sessionStore.clear(notify: false)
                return false
            }

            _ = try await refresh(with: refreshToken, notifyOnFailure: false)
            return true
        } catch {
            clearSession(notify: false)
            return false
        }
    }

    func login(phoneNumber: String, otp: String) async throws {
        let payload = try JSONEncoder().encode(LoginPayload(phoneNumber: phoneNumber, otp: otp))
        let response: AuthSessionPayload = try await apiClient.send(LoginRequest(body: payload))
        let session = response.toSession(fallbackRefreshToken: "")
        try persist(session)
    }

    func sendOTP(phoneNumber: String) async throws {
        let payload = try JSONEncoder().encode(OTPSendPayload(phoneNumber: phoneNumber))
        _ = try await apiClient.send(OTPSendRequest(body: payload)) as EmptyResponse
    }

    func logout() async {
        do {
            _ = try await apiClient.send(LogoutRequest()) as EmptyResponse
        } catch {
            // Best-effort server-side logout; local clear still proceeds.
        }

        clearSession(notify: true)
    }

    func validAccessToken() async throws -> String {
        if let token = sessionStore.accessToken, !isExpired(sessionStore.accessTokenExpiresAt) {
            return token
        }

        let refreshed = try await refreshSession()
        return refreshed.accessToken
    }

    func refreshSession() async throws -> AuthSession {
        guard let refreshToken = try tokenStore.readRefreshToken(), !refreshToken.isEmpty else {
            clearSession(notify: true)
            throw AuthError.missingRefreshToken
        }

        return try await refresh(with: refreshToken, notifyOnFailure: true)
    }

    func invalidateSession() {
        clearSession(notify: true)
    }

    func resetForDebug() {
        clearSession(notify: false)
    }

    private func refresh(with refreshToken: String, notifyOnFailure: Bool) async throws -> AuthSession {
        do {
            let refreshedSession = try await refreshCoordinator.refresh { [apiClient] in
                let payload = try JSONEncoder().encode(RefreshPayload(refreshToken: refreshToken))
                let response: AuthSessionPayload = try await apiClient.send(RefreshRequest(body: payload))
                return response.toSession(fallbackRefreshToken: refreshToken)
            }

            try persist(refreshedSession)
            return refreshedSession
        } catch {
            clearSession(notify: notifyOnFailure)
            throw error
        }
    }

    private func persist(_ session: AuthSession) throws {
        sessionStore.apply(session)
        try tokenStore.saveRefreshToken(session.refreshToken)
    }

    private func clearSession(notify: Bool) {
        sessionStore.clear(notify: notify)
        try? tokenStore.clearRefreshToken()
    }

    private func isExpired(_ expiryDate: Date?) -> Bool {
        guard let expiryDate else {
            return false
        }

        // 30-second buffer to avoid racing at exact expiration boundary.
        return expiryDate <= Date().addingTimeInterval(30)
    }
}

private struct LoginPayload: Encodable {
    let phoneNumber: String
    let otp: String
}

private struct RefreshPayload: Encodable {
    let refreshToken: String
}

private struct AuthSessionPayload: Decodable {
    let accessToken: String
    let refreshToken: String?
    let expiresIn: Int?
    let userId: String?

    func toSession(fallbackRefreshToken: String) -> AuthSession {
        let resolvedRefreshToken = (refreshToken?.isEmpty == false) ? (refreshToken ?? fallbackRefreshToken) : fallbackRefreshToken
        let expiresAt = Date().addingTimeInterval(TimeInterval(expiresIn ?? 3600))

        return AuthSession(
            accessToken: accessToken,
            refreshToken: resolvedRefreshToken,
            accessTokenExpiresAt: expiresAt,
            userId: userId
        )
    }
}

private struct OTPSendPayload: Encodable {
    let phoneNumber: String
}

private struct OTPSendRequest: APIRequest {
    typealias Response = EmptyResponse
    let endpoint: APIEndpoint

    init(body: Data) {
        endpoint = APIEndpoint(
            path: "/v1/auth/otp/send",
            method: .post,
            body: body,
            requiresAuth: false
        )
    }
}

private struct LoginRequest: APIRequest {
    typealias Response = AuthSessionPayload
    let endpoint: APIEndpoint

    init(body: Data) {
        endpoint = APIEndpoint(
            path: "/v1/auth/login",
            method: .post,
            body: body,
            requiresAuth: false
        )
    }
}

private struct RefreshRequest: APIRequest {
    typealias Response = AuthSessionPayload
    let endpoint: APIEndpoint

    init(body: Data) {
        endpoint = APIEndpoint(
            path: "/v1/auth/refresh",
            method: .post,
            body: body,
            requiresAuth: false
        )
    }
}

private struct LogoutRequest: APIRequest {
    typealias Response = EmptyResponse
    let endpoint = APIEndpoint(path: "/v1/auth/logout", method: .post, requiresAuth: true)
}