import Foundation

struct FieldError: Decodable, Sendable {
    let field: String
    let message: String
}

struct APIErrorPayload: Decodable, Sendable {
    let code: String
    let message: String
    let fieldErrors: [FieldError]?
}

enum NetworkError: Error {
    case invalidURL(String)
    case invalidResponse
    case unauthorized(APIErrorPayload?)
    case validation(APIErrorPayload?)
    case rateLimited(APIErrorPayload?)
    case serverError(statusCode: Int, payload: APIErrorPayload?)
    case requestFailed(statusCode: Int, payload: APIErrorPayload?)
    case offline(URLError?)
    case transport(URLError)
    case decoding(Error)
    case unknown(Error)
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL(let path):
            return "Invalid URL for path: \(path)"
        case .invalidResponse:
            return "Received a non-HTTP response."
        case .unauthorized(let payload):
            return payload?.message ?? "Your session is no longer valid."
        case .validation(let payload):
            return payload?.message ?? "Validation failed."
        case .rateLimited(let payload):
            return payload?.message ?? "Too many requests. Please try again later."
        case .serverError(_, let payload):
            return payload?.message ?? "The server returned an error."
        case .requestFailed(_, let payload):
            return payload?.message ?? "The request could not be completed."
        case .offline:
            return "You appear to be offline."
        case .transport(let error):
            return error.localizedDescription
        case .decoding(let error):
            return error.localizedDescription
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}

extension NetworkError {
    static func throwIfNeeded(
        statusCode: Int,
        data: Data,
        decoder: JSONDecoder = JSONDecoder()
    ) throws {
        guard !(200..<300).contains(statusCode) else {
            return
        }

        let payload = try? decoder.decode(APIErrorPayload.self, from: data)

        switch statusCode {
        case 401:
            throw NetworkError.unauthorized(payload)
        case 422, 400...499:
            if statusCode == 429 {
                throw NetworkError.rateLimited(payload)
            }
            throw NetworkError.validation(payload)
        case 500...599:
            throw NetworkError.serverError(statusCode: statusCode, payload: payload)
        default:
            throw NetworkError.requestFailed(statusCode: statusCode, payload: payload)
        }
    }
}