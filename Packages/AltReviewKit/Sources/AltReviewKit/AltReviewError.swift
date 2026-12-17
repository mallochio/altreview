import Foundation

/// Errors surfaced by the AltReview data layer.
public enum AltReviewError: Error, Equatable, LocalizedError, Sendable {
    /// A feature is not available in the current mode or configuration.
    case capabilityUnavailable(Feature, CapabilityState)
    /// The request needs an authenticated OpenReview identity.
    case unauthenticated
    /// The signed-in identity cannot read or act on the requested resource.
    case accessDenied
    /// The server asked the client to slow down.
    case rateLimited(retryAfterSeconds: Int?)
    /// The server is temporarily unavailable after retries.
    case serverUnavailable
    /// The caller supplied invalid input.
    case invalidInput(String)
    /// The preview token has expired.
    case previewExpired
    /// The preview token is unknown, consumed, or for a different write kind.
    case confirmationInvalid
    /// A concurrent duplicate write is already in flight.
    case duplicateRequest
    /// A payload exceeds the allowed byte limit.
    case payloadTooLarge(limitBytes: Int)
    /// The downloaded or uploaded content type is not allowed.
    case unsupportedContentType(String)
    /// The server response could not be decoded or lacked required fields.
    case malformedResponse
    /// The operation was cancelled.
    case cancelled

    /// A human-readable description of the error.
    public var errorDescription: String? {
        switch self {
        case let .capabilityUnavailable(feature, state):
            return "\(feature.rawValue) is unavailable: \(describe(state))"
        case .unauthenticated:
            return "A signed-in OpenReview session is required."
        case .accessDenied:
            return "You do not have access to this OpenReview content."
        case let .rateLimited(retryAfterSeconds):
            if let retryAfterSeconds {
                return "Rate limited. Retry after \(retryAfterSeconds) seconds."
            }
            return "Rate limited by OpenReview."
        case .serverUnavailable:
            return "OpenReview is temporarily unavailable."
        case let .invalidInput(message):
            return message
        case .previewExpired:
            return "This preview has expired. Prepare the action again."
        case .confirmationInvalid:
            return "This confirmation is no longer valid."
        case .duplicateRequest:
            return "This action is already being confirmed."
        case let .payloadTooLarge(limitBytes):
            return "The file exceeds the \(limitBytes)-byte limit."
        case let .unsupportedContentType(type):
            return "Unsupported content type: \(type)."
        case .malformedResponse:
            return "OpenReview returned an unexpected response."
        case .cancelled:
            return "The request was cancelled."
        }
    }

    /// Describes a capability state for diagnostics.
    private func describe(_ state: CapabilityState) -> String {
        switch state {
        case .supported:
            "supported"
        case let .localOnly(note):
            "local only (\(note))"
        case let .requiresOfficialApproval(reason):
            "requires official approval (\(reason))"
        case let .unsupported(reason):
            "unsupported (\(reason))"
        }
    }
}
