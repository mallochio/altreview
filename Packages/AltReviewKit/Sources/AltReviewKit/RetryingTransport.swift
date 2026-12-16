import Foundation
import HTTPTypes
import OpenAPIRuntime

/// Retry configuration for OpenReview reads.
struct RetryPolicy: Sendable {
    /// The total number of attempts including the first request.
    let maxAttempts: Int
    /// The base delay for capped exponential backoff.
    let baseDelaySeconds: Double
    /// The maximum delay for capped exponential backoff.
    let maxDelaySeconds: Double
    /// The injectable sleep function.
    let sleep: @Sendable (Double) async throws -> Void

    /// Creates a retry policy.
    init(
        maxAttempts: Int = 3,
        baseDelaySeconds: Double = 0.5,
        maxDelaySeconds: Double = 8,
        sleep: @escaping @Sendable (Double) async throws -> Void = { seconds in
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
        }
    ) {
        self.maxAttempts = maxAttempts
        self.baseDelaySeconds = baseDelaySeconds
        self.maxDelaySeconds = maxDelaySeconds
        self.sleep = sleep
    }
}

/// Retries idempotent reads on 429 and 5xx while never retrying writes.
struct RetryingTransport: ClientTransport {
    /// The wrapped transport.
    let base: any ClientTransport
    /// The retry policy.
    let policy: RetryPolicy

    /// Sends a request with retry handling for reads only.
    func send(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String
    ) async throws -> (HTTPResponse, HTTPBody?) {
        let isRead = request.method == .get || request.method == .head
        var attempt = 1
        while true {
            let response = try await base.send(
                request,
                body: body,
                baseURL: baseURL,
                operationID: operationID
            )
            guard isRead,
                  attempt < policy.maxAttempts,
                  Self.isRetryable(response.0.status.code)
            else {
                return response
            }
            let delay = Self.delay(
                response: response.0,
                attempt: attempt,
                policy: policy
            )
            try await policy.sleep(delay)
            attempt += 1
        }
    }

    /// Returns whether a status code is retryable for reads.
    private static func isRetryable(_ statusCode: Int) -> Bool {
        statusCode == 429 || [500, 502, 503, 504].contains(statusCode)
    }

    /// Computes the delay, honoring Retry-After and capping backoff.
    private static func delay(
        response: HTTPResponse,
        attempt: Int,
        policy: RetryPolicy
    ) -> Double {
        if let header = response.headerFields[.retryAfter],
           let seconds = Double(header.trimmingCharacters(in: .whitespaces))
        {
            return max(0, seconds)
        }
        let backoff = policy.baseDelaySeconds * pow(2, Double(attempt - 1))
        return min(max(0, backoff), policy.maxDelaySeconds)
    }
}

/// Adds the OpenReview access-token cookie to every request.
struct CookieTransport: ClientTransport {
    /// The wrapped transport.
    let base: any ClientTransport
    /// The session access token.
    let accessToken: String

    /// Sends a request with the OpenReview cookie attached.
    func send(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String
    ) async throws -> (HTTPResponse, HTTPBody?) {
        var request = request
        if !accessToken.isEmpty {
            request.headerFields[.cookie] = "openreview.accessToken=\(accessToken)"
        }
        return try await base.send(
            request,
            body: body,
            baseURL: baseURL,
            operationID: operationID
        )
    }
}
