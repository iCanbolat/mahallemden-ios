import Foundation

protocol NetworkTransport: Sendable {
    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse)
}

protocol NetworkMiddleware: Sendable {
    func prepare(_ request: URLRequest) async throws -> URLRequest
    func didReceive(data: Data, response: HTTPURLResponse, for request: URLRequest) async
    func didFail(with error: Error, for request: URLRequest) async
}

extension NetworkMiddleware {
    func prepare(_ request: URLRequest) async throws -> URLRequest {
        request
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

        do {
            let (data, response) = try await transport.send(urlRequest)
            try request.validate(response: response, data: data)

            for middleware in middlewares {
                await middleware.didReceive(data: data, response: response, for: urlRequest)
            }

            return try decode(Request.Response.self, from: data, using: request.decoder)
        } catch {
            for middleware in middlewares {
                await middleware.didFail(with: error, for: urlRequest)
            }
            throw error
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
}