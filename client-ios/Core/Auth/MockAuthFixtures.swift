import Foundation

enum MockAuthFixtures {
    static var responses: [String: MockTransportResponse] {
        [
            "\(HTTPMethod.post.rawValue) /v1/auth/otp/send": MockTransportResponse(
                statusCode: 200,
                body: Data("{}".utf8)
            ),
            "\(HTTPMethod.post.rawValue) /v1/auth/login": MockTransportResponse(
                statusCode: 200,
                body: Data(loginSuccessJSON.utf8)
            ),
            "\(HTTPMethod.post.rawValue) /v1/auth/refresh": MockTransportResponse(
                statusCode: 200,
                body: Data(refreshSuccessJSON.utf8)
            ),
            "\(HTTPMethod.post.rawValue) /v1/auth/logout": MockTransportResponse(
                statusCode: 200,
                body: Data("{}".utf8)
            )
        ]
    }

    private static let loginSuccessJSON = """
    {
      "accessToken": "mock-access-token-initial",
      "refreshToken": "mock-refresh-token",
      "expiresIn": 3600,
      "userId": "user-001"
    }
    """

    private static let refreshSuccessJSON = """
    {
      "accessToken": "mock-access-token-refreshed",
      "refreshToken": "mock-refresh-token",
      "expiresIn": 3600,
      "userId": "user-001"
    }
    """
}