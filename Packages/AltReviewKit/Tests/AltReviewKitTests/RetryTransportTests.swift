@testable import AltReviewKit
import Foundation
import HTTPTypes
import OpenAPIRuntime
import Testing

@Suite("Retry and cookie transport policy")
struct RetryTransportTests {
    @Test("Reads honor Retry-After on 429 and then succeed")
    func retryAfter() async throws {
        let mock = MockTransport(responses: [
            MockResponse(statusCode: 429, headers: ["Retry-After": "2"], body: nil),
            MockResponse.json("{\"notes\":[]}"),
        ])
        let recorder = DelayRecorder()
        let transport = RetryingTransport(
            base: mock,
            policy: RetryPolicy(
                maxAttempts: 3,
                baseDelaySeconds: 0.5,
                maxDelaySeconds: 8,
                sleep: { await recorder.record($0) }
            )
        )
        let (response, _) = try await transport.send(
            getRequest("/notes"),
            body: nil,
            baseURL: baseURL,
            operationID: "getNotes"
        )
        #expect(response.status.code == 200)
        #expect(await recorder.delays() == [2])
        #expect(await mock.allRequests().count == 2)
    }

    @Test("Reads retry 5xx with capped exponential backoff")
    func retryServerErrors() async throws {
        let mock = MockTransport(responses: [
            MockResponse(statusCode: 503, headers: [:], body: nil),
            MockResponse(statusCode: 502, headers: [:], body: nil),
            MockResponse.json("{\"notes\":[]}"),
        ])
        let recorder = DelayRecorder()
        let transport = RetryingTransport(
            base: mock,
            policy: RetryPolicy(
                maxAttempts: 3,
                baseDelaySeconds: 0.5,
                maxDelaySeconds: 4,
                sleep: { await recorder.record($0) }
            )
        )
        let (response, _) = try await transport.send(
            getRequest("/notes"),
            body: nil,
            baseURL: baseURL,
            operationID: "getNotes"
        )
        #expect(response.status.code == 200)
        #expect(await recorder.delays() == [0.5, 1.0])
        #expect(await mock.allRequests().count == 3)
    }

    @Test("Writes are never retried automatically")
    func writesNotRetried() async throws {
        let mock = MockTransport(responses: [
            MockResponse(statusCode: 503, headers: [:], body: nil),
            MockResponse.json("{\"id\":\"edit\"}"),
        ])
        let recorder = DelayRecorder()
        let transport = RetryingTransport(
            base: mock,
            policy: RetryPolicy(
                maxAttempts: 3,
                sleep: { await recorder.record($0) }
            )
        )
        let request = try HTTPRequest(
            method: .post,
            url: #require(URL(string: "https://api2.openreview.net/notes/edits"))
        )
        let (response, _) = try await transport.send(
            request,
            body: nil,
            baseURL: baseURL,
            operationID: "createNoteEdit"
        )
        #expect(response.status.code == 503)
        #expect(await recorder.delays().isEmpty)
        #expect(await mock.allRequests().count == 1)
    }

    @Test("Client errors are not retried")
    func clientErrorsNotRetried() async throws {
        let mock = MockTransport(responses: [
            MockResponse(statusCode: 403, headers: [:], body: nil),
            MockResponse.json("{\"notes\":[]}"),
        ])
        let recorder = DelayRecorder()
        let transport = RetryingTransport(
            base: mock,
            policy: RetryPolicy(
                maxAttempts: 3,
                sleep: { await recorder.record($0) }
            )
        )
        let (response, _) = try await transport.send(
            getRequest("/notes"),
            body: nil,
            baseURL: baseURL,
            operationID: "getNotes"
        )
        #expect(response.status.code == 403)
        #expect(await recorder.delays().isEmpty)
        #expect(await mock.allRequests().count == 1)
    }

    @Test("Cookie transport injects the OpenReview access token")
    func cookieInjection() async throws {
        let mock = MockTransport(responses: [MockResponse.json("{}")])
        let transport = CookieTransport(base: mock, accessToken: "token-123")
        _ = try await transport.send(
            getRequest("/notes"),
            body: nil,
            baseURL: baseURL,
            operationID: "getNotes"
        )
        let cookie = await mock.allRequests().first?.cookie
        #expect(cookie == "openreview.accessToken=token-123")
    }

    private var baseURL: URL {
        URL(string: "https://api2.openreview.net")!
    }

    private func getRequest(_ path: String) -> HTTPRequest {
        HTTPRequest(
            method: .get,
            url: URL(string: "https://api2.openreview.net\(path)")!
        )
    }
}

private actor DelayRecorder {
    private var values: [Double] = []

    func record(_ delay: Double) {
        values.append(delay)
    }

    func delays() -> [Double] {
        values
    }
}
