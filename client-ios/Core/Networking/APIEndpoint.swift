import Foundation

struct APIEndpoint: Sendable {
    let path: String
    let method: HTTPMethod
    var queryItems: [URLQueryItem]
    var headers: [String: String]
    var body: Data?
    var timeoutInterval: TimeInterval
    var requiresAuth: Bool

    init(
        path: String,
        method: HTTPMethod = .get,
        queryItems: [URLQueryItem] = [],
        headers: [String: String] = [:],
        body: Data? = nil,
        timeoutInterval: TimeInterval = 30,
        requiresAuth: Bool = false
    ) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.headers = headers
        self.body = body
        self.timeoutInterval = timeoutInterval
        self.requiresAuth = requiresAuth
    }

    var normalizedPath: String {
        path.hasPrefix("/") ? path : "/\(path)"
    }
}