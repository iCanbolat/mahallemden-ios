import Foundation

protocol APIRequest: Sendable {
    associatedtype Response: Decodable

    var endpoint: APIEndpoint { get }
    var decoder: JSONDecoder { get }
    func validate(response: HTTPURLResponse, data: Data) throws
}

extension APIRequest {
    var decoder: JSONDecoder {
        JSONDecoder()
    }

    func validate(response: HTTPURLResponse, data: Data) throws {
        try NetworkError.throwIfNeeded(statusCode: response.statusCode, data: data)
    }
}

struct EmptyResponse: Codable, Sendable {}