import Foundation
import OpenAPIRuntime

/// Dependencies for constructing the live OpenReview service.
struct LiveServiceDependencies: Sendable {
    /// The OpenReview server.
    let server: OpenReviewServer
    /// The base transport, normally URLSessionTransport in production or a mock in tests.
    let transport: any ClientTransport
    /// The OpenReview session access token.
    let accessToken: String
    /// The signed-in viewer identity.
    let viewer: ViewerIdentity
    /// The approval configuration.
    let configuration: ServiceConfiguration
    /// The retry policy for reads.
    let retryPolicy: RetryPolicy
    /// The injectable clock.
    let now: @Sendable () -> Date
    /// The injectable token generator.
    let makeToken: @Sendable () -> String
    /// The injectable idempotency key generator.
    let makeKey: @Sendable () -> String
    /// The injectable identifier generator.
    let makeID: @Sendable () -> String
}
