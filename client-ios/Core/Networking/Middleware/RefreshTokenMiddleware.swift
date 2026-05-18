import Foundation

struct RefreshTokenMiddleware: NetworkMiddleware {
    let authManager: AuthManager

    func recover(from error: Error, for request: URLRequest) async throws -> URLRequest? {
        guard isUnauthorized(error), shouldRetry(request: request) else {
            return nil
        }

        do {
            let refreshedSession = try await authManager.refreshSession()
            var retriedRequest = request
            retriedRequest.setValue(nil, forHTTPHeaderField: InternalRequestHeader.requiresAuth)
            retriedRequest.setValue("Bearer \(refreshedSession.accessToken)", forHTTPHeaderField: "Authorization")
            return retriedRequest
        } catch {
            await authManager.invalidateSession()
            throw error
        }
    }

    private func shouldRetry(request: URLRequest) -> Bool {
        guard let path = request.url?.path else {
            return false
        }

        if path.hasPrefix("/v1/auth/login") || path.hasPrefix("/v1/auth/refresh") {
            return false
        }

        if request.value(forHTTPHeaderField: "Authorization") != nil {
            return true
        }

        return request.value(forHTTPHeaderField: InternalRequestHeader.requiresAuth) == "1"
    }

    private func isUnauthorized(_ error: Error) -> Bool {
        if case NetworkError.unauthorized = error {
            return true
        }

        return false
    }
}