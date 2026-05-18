import Foundation
import OSLog

struct LoggingMiddleware: NetworkMiddleware {
    let isEnabled: Bool
    private let logger: Logger

    init(isEnabled: Bool = true, subsystem: String? = nil, category: String = "network") {
        self.isEnabled = isEnabled
        self.logger = Logger(
            subsystem: subsystem ?? Bundle.main.bundleIdentifier ?? "com.mahallemden.consumer",
            category: category
        )
    }

    func prepare(_ request: URLRequest) async throws -> URLRequest {
        guard isEnabled else {
            return request
        }

        logger.debug(
            "REQ \(request.httpMethod ?? "-", privacy: .public) \(request.url?.absoluteString ?? "-", privacy: .public)"
        )
        return request
    }

    func didReceive(data: Data, response: HTTPURLResponse, for request: URLRequest) async {
        guard isEnabled else {
            return
        }

        logger.debug(
            "RES \(request.httpMethod ?? "-", privacy: .public) \(request.url?.absoluteString ?? "-", privacy: .public) status=\(response.statusCode, privacy: .public) bytes=\(data.count, privacy: .public)"
        )
    }

    func didFail(with error: Error, for request: URLRequest) async {
        guard isEnabled else {
            return
        }

        logger.error(
            "ERR \(request.httpMethod ?? "-", privacy: .public) \(request.url?.absoluteString ?? "-", privacy: .public) error=\(error.localizedDescription, privacy: .public)"
        )
    }
}