import Foundation

enum InternalRequestHeader {
    static let requiresAuth = "X-Mahallemden-Requires-Auth"
}

protocol NetworkTransport: Sendable {
    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse)
}

protocol NetworkMiddleware: Sendable {
    func prepare(_ request: URLRequest) async throws -> URLRequest
    func recover(from error: Error, for request: URLRequest) async throws -> URLRequest?
    func didReceive(data: Data, response: HTTPURLResponse, for request: URLRequest) async
    func didFail(with error: Error, for request: URLRequest) async
}

extension NetworkMiddleware {
    func prepare(_ request: URLRequest) async throws -> URLRequest {
        request
    }

    func recover(from error: Error, for request: URLRequest) async throws -> URLRequest? {
        nil
    }

    func didReceive(data: Data, response: HTTPURLResponse, for request: URLRequest) async {}

    func didFail(with error: Error, for request: URLRequest) async {}
}

struct APIClient: Sendable {
    let baseURL: URL
    let transport: any NetworkTransport
    let middlewares: [any NetworkMiddleware]

    init(
        baseURL: URL,
        transport: any NetworkTransport,
        middlewares: [any NetworkMiddleware] = []
    ) {
        self.baseURL = baseURL
        self.transport = transport
        self.middlewares = middlewares
    }

    func send<Request: APIRequest>(_ request: Request) async throws -> Request.Response {
        var urlRequest = try buildURLRequest(for: request.endpoint)

        for middleware in middlewares {
            urlRequest = try await middleware.prepare(urlRequest)
        }

        let transportRequest = sanitizeInternalHeaders(in: urlRequest)

        do {
            let (data, response) = try await transport.send(transportRequest)
            try request.validate(response: response, data: data)

            for middleware in middlewares {
                await middleware.didReceive(data: data, response: response, for: transportRequest)
            }

            return try decode(Request.Response.self, from: data, using: request.decoder)
        } catch let originalError {
            do {
                if let recoveredRequest = try await recoverRequest(from: originalError, for: transportRequest) {
                    let sanitizedRecoveredRequest = sanitizeInternalHeaders(in: recoveredRequest)
                    let (data, response) = try await transport.send(sanitizedRecoveredRequest)
                    try request.validate(response: response, data: data)

                    for middleware in middlewares {
                        await middleware.didReceive(data: data, response: response, for: sanitizedRecoveredRequest)
                    }

                    return try decode(Request.Response.self, from: data, using: request.decoder)
                }
            } catch let retryError {
                for middleware in middlewares {
                    await middleware.didFail(with: retryError, for: transportRequest)
                }
                throw retryError
            }

            for middleware in middlewares {
                await middleware.didFail(with: originalError, for: transportRequest)
            }

            throw originalError
        }
    }

    private func buildURLRequest(for endpoint: APIEndpoint) throws -> URLRequest {
        let trimmedPath = endpoint.normalizedPath.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let resolvedURL = trimmedPath.isEmpty ? baseURL : baseURL.appendingPathComponent(trimmedPath)

        guard var components = URLComponents(url: resolvedURL, resolvingAgainstBaseURL: false) else {
            throw NetworkError.invalidURL(endpoint.path)
        }

        if !endpoint.queryItems.isEmpty {
            components.queryItems = endpoint.queryItems
        }

        guard let finalURL = components.url else {
            throw NetworkError.invalidURL(endpoint.path)
        }

        var request = URLRequest(url: finalURL, timeoutInterval: endpoint.timeoutInterval)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body

        var headers = endpoint.headers
        if headers["Accept"] == nil {
            headers["Accept"] = "application/json"
        }
        if endpoint.body != nil && headers["Content-Type"] == nil {
            headers["Content-Type"] = "application/json"
        }
        if endpoint.requiresAuth {
            headers[InternalRequestHeader.requiresAuth] = "1"
        }

        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        return request
    }

    private func decode<Response: Decodable>(
        _ type: Response.Type,
        from data: Data,
        using decoder: JSONDecoder
    ) throws -> Response {
        if data.isEmpty {
            if Response.self == EmptyResponse.self {
                return EmptyResponse() as! Response
            }

            throw NetworkError.decoding(
                NSError(
                    domain: "APIClient",
                    code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "Expected a response body but received empty data."]
                )
            )
        }

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw NetworkError.decoding(error)
        }
    }

    private func recoverRequest(from error: Error, for request: URLRequest) async throws -> URLRequest? {
        for middleware in middlewares {
            if let recoveredRequest = try await middleware.recover(from: error, for: request) {
                return recoveredRequest
            }
        }

        return nil
    }

    private func sanitizeInternalHeaders(in request: URLRequest) -> URLRequest {
        var request = request
        request.setValue(nil, forHTTPHeaderField: InternalRequestHeader.requiresAuth)
        return request
    }
}