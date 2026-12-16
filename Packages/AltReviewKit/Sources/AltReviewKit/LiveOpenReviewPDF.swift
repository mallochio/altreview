import Foundation
import HTTPTypes
import OpenAPIRuntime
import OpenReviewAPI

extension LiveOpenReviewService {
    /// Downloads and validates bounded PDF bytes for a readable paper.
    func paperPDF(id: String) async throws -> Data {
        try require(.paperPDF)
        guard let note = try await fetchNote(id: id),
              note.redacted(by: viewer) != nil
        else {
            throw AltReviewError.accessDenied
        }
        let url = try pdfURL(id: id)
        let request = HTTPRequest(
            method: .get,
            url: url,
            headerFields: [.accept: "application/pdf"]
        )
        return try await run {
            let (response, body) = try await transport.send(
                request,
                body: nil,
                baseURL: server.url,
                operationID: "getPdf"
            )
            try validate(status: response.status.code)
            guard let body else {
                throw AltReviewError.malformedResponse
            }
            if case let .known(length) = body.length,
               length > Int64(DownloadLimits.maxPDFBytes)
            {
                throw AltReviewError.payloadTooLarge(
                    limitBytes: DownloadLimits.maxPDFBytes
                )
            }
            let data = try await collectPDF(body)
            return try DownloadValidator.validatePDF(data)
        }
    }

    /// Builds the PDF download URL.
    private func pdfURL(id: String) throws -> URL {
        guard var components = URLComponents(
            url: server.url,
            resolvingAgainstBaseURL: false
        ) else {
            throw AltReviewError.malformedResponse
        }
        components.path = "/pdf"
        components.queryItems = [URLQueryItem(name: "id", value: id)]
        guard let url = components.url else {
            throw AltReviewError.malformedResponse
        }
        return url
    }

    /// Validates a binary response status.
    private func validate(status: Int) throws {
        switch status {
        case 200:
            return
        case 401:
            throw AltReviewError.unauthenticated
        case 403, 404:
            throw AltReviewError.accessDenied
        case 429:
            throw AltReviewError.rateLimited(retryAfterSeconds: nil)
        case 500, 502, 503, 504:
            throw AltReviewError.serverUnavailable
        default:
            throw AltReviewError.serverUnavailable
        }
    }

    /// Collects PDF bytes with a byte cap.
    private func collectPDF(_ body: HTTPBody) async throws -> Data {
        do {
            return try await Data(
                collecting: body,
                upTo: DownloadLimits.maxPDFBytes
            )
        } catch {
            throw AltReviewError.payloadTooLarge(
                limitBytes: DownloadLimits.maxPDFBytes
            )
        }
    }
}
