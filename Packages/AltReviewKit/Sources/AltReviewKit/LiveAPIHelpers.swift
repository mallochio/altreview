import Foundation
import OpenReviewAPI

/// Parses and builds pagination cursors.
enum Cursor {
    /// Parses a cursor into a non-negative offset.
    static func offset(_ cursor: String?) throws -> Int {
        guard let cursor, !cursor.isEmpty else {
            return 0
        }
        guard let value = Int(cursor), value >= 0 else {
            throw AltReviewError.invalidInput("Invalid pagination cursor.")
        }
        return value
    }

    /// Builds the next cursor when more results exist.
    static func next(
        offset: Int,
        pageCount: Int,
        limit: Int,
        total: Int?
    ) -> String? {
        if let total {
            return offset + pageCount < total ? String(offset + pageCount) : nil
        }
        return pageCount >= limit ? String(offset + pageCount) : nil
    }
}

/// Maps OpenReview HTTP errors to public errors.
enum APIErrorMapper {
    /// Maps a status code and OpenReview error body.
    static func map(
        statusCode: Int,
        error: Components.Schemas._Error?
    ) -> AltReviewError {
        let name = error?.name ?? ""
        switch statusCode {
        case 401:
            return .unauthenticated
        case 403:
            return name == "ChallengeRequiredError" ? .unauthenticated : .accessDenied
        case 404:
            return .accessDenied
        case 400, 422:
            return .invalidInput(error?.message ?? "Invalid OpenReview request.")
        case 426:
            return .invalidInput("OpenReview rejected the client version.")
        case 429:
            return .rateLimited(retryAfterSeconds: nil)
        case 500, 502, 503, 504:
            return .serverUnavailable
        default:
            return .serverUnavailable
        }
    }
}
