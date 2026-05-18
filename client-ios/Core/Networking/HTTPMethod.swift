// MARK: - HTTPMethod
// Shared request verb type used by APIEndpoint and transports.
enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}