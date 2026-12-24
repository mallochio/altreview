import Foundation
import OpenReviewAPI

extension LiveOpenReviewService {
    /// The most note IDs sent in one `GET /notes` request, which keeps the URL near 600 bytes.
    static let paperBatchSize = 50

    /// Returns readable papers with one request per chunk of IDs, keeping chunks that succeed when another fails.
    func papers(ids: [String]) async throws -> [Paper] {
        try require(.paperReading)
        var papers: [Paper] = []
        for start in stride(from: 0, to: ids.count, by: Self.paperBatchSize) {
            try Task.checkCancellation()
            let end = min(start + Self.paperBatchSize, ids.count)
            await papers.append(contentsOf: paperChunk(Array(ids[start ..< end])))
        }
        return papers
    }

    /// Fetches one chunk, reading its IDs one by one if the server denies the chunk as a whole.
    private func paperChunk(_ ids: [String]) async -> [Paper] {
        do {
            return try await fetchNotes(ids: ids).compactMap { LiveMapping.paper(from: $0, viewer: viewer) }
        } catch AltReviewError.accessDenied {
            var papers: [Paper] = []
            for id in ids {
                if let paper = try? await paper(id: id) { papers.append(paper) }
            }
            return papers
        } catch {
            return []
        }
    }

    /// Fetches the notes for a list of IDs in one request.
    private func fetchNotes(ids: [String]) async throws -> [OpenReviewNote] {
        let input = Operations.GetNotes.Input(
            query: .init(ids: .init(value1: ids.joined(separator: ",")), details: "replyCount", limit: ids.count)
        )
        return try await run {
            switch try await client.getNotes(input) {
            case let .ok(response):
                try (response.body.json.notes ?? []).compactMap(OpenReviewNote.from)
            case let .default(statusCode, response):
                throw APIErrorMapper.map(statusCode: statusCode, error: try? response.body.json)
            }
        }
    }
}
