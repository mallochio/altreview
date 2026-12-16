import Foundation
import OpenAPIURLSession
import OpenReviewAPI

/// OpenReview API v2 server endpoints.
public enum OpenReviewServer: String, CaseIterable, Sendable {
    /// The production OpenReview API server.
    case production = "https://api2.openreview.net"
    /// The development OpenReview API server.
    case development = "https://devapi2.openreview.net"

    /// The server base URL used by the generated client.
    public var url: URL {
        guard let url = URL(string: rawValue) else {
            preconditionFailure("Invalid OpenReview server URL: \(rawValue)")
        }
        return url
    }

    /// A human-readable server name for display.
    public var displayName: String {
        switch self {
        case .production:
            "OpenReview"
        case .development:
            "OpenReview Development"
        }
    }
}

/// Creates OpenReview API clients backed by URLSession.
public struct OpenReviewClientFactory: Sendable {
    /// Creates a client factory.
    public init() {}

    /// Builds a client for the selected server.
    public func makeClient(server: OpenReviewServer = .production) -> OpenReviewAPI.Client {
        OpenReviewAPI.Client(
            serverURL: server.url,
            transport: URLSessionTransport()
        )
    }
}
