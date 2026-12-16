import Foundation

/// Download byte limits enforced before parsing.
enum DownloadLimits {
    /// The maximum PDF download size.
    static let maxPDFBytes = 50 * 1024 * 1024
    /// The maximum general attachment download size.
    static let maxAttachmentBytes = 25 * 1024 * 1024
}

/// Validates downloaded bytes before they reach a parser.
enum DownloadValidator {
    /// Validates bounded PDF bytes.
    static func validatePDF(_ data: Data) throws -> Data {
        guard data.count <= DownloadLimits.maxPDFBytes else {
            throw AltReviewError.payloadTooLarge(limitBytes: DownloadLimits.maxPDFBytes)
        }
        guard data.starts(with: Data("%PDF-".utf8)) else {
            throw AltReviewError.unsupportedContentType(detectedType(for: data))
        }
        return data
    }

    /// Detects a coarse content type for an invalid PDF payload.
    private static func detectedType(for data: Data) -> String {
        let prefix = String(data: data.prefix(64), encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? ""
        if prefix.hasPrefix("<html") || prefix.hasPrefix("<!doctype") {
            return "text/html"
        }
        return "application/octet-stream"
    }
}
