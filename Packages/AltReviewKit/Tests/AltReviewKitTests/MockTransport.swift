@testable import AltReviewKit
import Foundation
import HTTPTypes
import OpenAPIRuntime

struct MockResponse: Sendable {
    let statusCode: Int
    let headers: [String: String]
    let body: Data?

    init(
        statusCode: Int = 200,
        headers: [String: String] = ["Content-Type": "application/json"],
        body: Data? = nil
    ) {
        self.statusCode = statusCode
        self.headers = headers
        self.body = body
    }

    static func json(
        _ text: String,
        statusCode: Int = 200,
        headers: [String: String] = [:]
    ) -> MockResponse {
        var merged = ["Content-Type": "application/json"]
        for (key, value) in headers {
            merged[key] = value
        }
        return MockResponse(
            statusCode: statusCode,
            headers: merged,
            body: Data(text.utf8)
        )
    }
}

struct RecordedRequest: Sendable {
    let method: String
    let path: String
    let operationID: String
    let cookie: String?
    let body: Data?
}

enum MockTransportError: Error {
    case noResponse
}

actor MockTransport: ClientTransport {
    private var responses: [MockResponse]
    private(set) var requests: [RecordedRequest] = []

    init(responses: [MockResponse] = []) {
        self.responses = responses
    }

    func enqueue(_ response: MockResponse) {
        responses.append(response)
    }

    func allRequests() -> [RecordedRequest] {
        requests
    }

    func send(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL _: URL,
        operationID: String
    ) async throws -> (HTTPResponse, HTTPBody?) {
        let bodyData = try await collect(body)
        requests.append(
            RecordedRequest(
                method: request.method.rawValue,
                path: request.path ?? "",
                operationID: operationID,
                cookie: request.headerFields[.cookie],
                body: bodyData
            )
        )
        guard !responses.isEmpty else {
            throw MockTransportError.noResponse
        }
        let mock = responses.removeFirst()
        var fields = HTTPFields()
        for (name, value) in mock.headers {
            if let fieldName = HTTPField.Name(name) {
                fields[fieldName] = value
            }
        }
        let response = HTTPResponse(
            status: .init(code: mock.statusCode),
            headerFields: fields
        )
        return (response, mock.body.map { HTTPBody($0) })
    }

    private func collect(_ body: HTTPBody?) async throws -> Data? {
        guard let body else {
            return nil
        }
        return try await Data(collecting: body, upTo: 10 * 1024 * 1024)
    }
}
