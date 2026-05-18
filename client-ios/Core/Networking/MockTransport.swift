import Foundation

struct MockTransportResponse: Sendable {
    let statusCode: Int
    let headers: [String: String]
    let body: Data

    init(
        statusCode: Int = 200,
        headers: [String: String] = ["Content-Type": "application/json"],
        body: Data = Data("{}".utf8)
    ) {
        self.statusCode = statusCode
        self.headers = headers
        self.body = body
    }
}

actor MockTransport: NetworkTransport {
    private let responses: [String: MockTransportResponse]
    private let latency: Duration

    init(
        responses: [String: MockTransportResponse] = [:],
        latency: Duration = .milliseconds(250)
    ) {
        self.responses = responses
        self.latency = latency
    }

    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        try await Task.sleep(for: latency)

        guard let url = request.url else {
            throw NetworkError.invalidURL("missing request URL")
        }

        let key = Self.key(for: request)
        let fallbackPayload = Data(
            "{\"code\":\"mock_not_found\",\"message\":\"No mock response registered for \(key)\",\"fieldErrors\":null}".utf8
        )

        let mockResponse = responses[key] ?? MockTransportResponse(statusCode: 404, body: fallbackPayload)

        guard let response = HTTPURLResponse(
            url: url,
            statusCode: mockResponse.statusCode,
            httpVersion: "HTTP/1.1",
            headerFields: mockResponse.headers
        ) else {
            throw NetworkError.invalidResponse
        }

        return (mockResponse.body, response)
    }

    nonisolated private static func key(for request: URLRequest) -> String {
        let method = request.httpMethod ?? HTTPMethod.get.rawValue
        let path = request.url?.path ?? "/"
        return "\(method) \(path)"
    }
}