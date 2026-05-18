import Foundation

struct AuthMiddleware: NetworkMiddleware {
    let authManager: AuthManager

    func prepare(_ request: URLRequest) async throws -> URLRequest {
        guard request.value(forHTTPHeaderField: InternalRequestHeader.requiresAuth) == "1" else {
            return request
        }

        var authenticatedRequest = request
        authenticatedRequest.setValue(nil, forHTTPHeaderField: InternalRequestHeader.requiresAuth)

        do {
            let accessToken = try await authManager.validAccessToken()
            authenticatedRequest.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
            return authenticatedRequest
        } catch {
            await authManager.invalidateSession()
            throw error
        }
    }
}