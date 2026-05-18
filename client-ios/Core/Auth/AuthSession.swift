import Foundation

struct AuthSession: Codable, Sendable, Equatable {
    let accessToken: String
    let refreshToken: String
    let accessTokenExpiresAt: Date?
    let userId: String?

    init(
        accessToken: String,
        refreshToken: String,
        accessTokenExpiresAt: Date? = nil,
        userId: String? = nil
    ) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.accessTokenExpiresAt = accessTokenExpiresAt
        self.userId = userId
    }
}