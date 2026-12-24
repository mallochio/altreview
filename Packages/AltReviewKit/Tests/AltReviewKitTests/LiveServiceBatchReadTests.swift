@testable import AltReviewKit
import Foundation
import Testing

@Suite("Live batch paper reads with mocked transport")
struct LiveServiceBatchReadTests {
    private func requestedIDs(_ request: RecordedRequest) -> [String] {
        let items = URLComponents(string: "https://openreview.test" + request.path)?.queryItems ?? []
        return items.filter { $0.name == "ids" }.flatMap { ($0.value ?? "").split(separator: ",").map(String.init) }
    }

    private func notes(_ ids: some Sequence<String>) -> MockResponse {
        MockResponse.json(makeNotesResponse(ids.map { makePaperJSON(id: $0) }))
    }

    @Test("Batch paper read sends one getNotes request per chunk of 50 IDs")
    func oneRequestPerChunk() async throws {
        let ids = (0 ..< 120).map { "paper-\($0)" }
        let chunks = [Array(ids[0 ..< 50]), Array(ids[50 ..< 100]), Array(ids[100...])]
        let mock = MockTransport(responses: chunks.map(notes))
        let service = makeLiveService(transport: mock, configuration: approvedReadConfig())
        let papers = try await service.papers(ids: ids)
        #expect(Set(papers.map(\.id)) == Set(ids))
        let requests = await mock.allRequests()
        #expect(requests.map(\.operationID) == ["getNotes", "getNotes", "getNotes"])
        #expect(requests.map(requestedIDs) == chunks)
    }

    @Test("A failed chunk drops only its own papers")
    func failedChunkKeepsOthers() async throws {
        let ids = (0 ..< 120).map { "paper-\($0)" }
        let mock = MockTransport(responses: [
            notes(ids[0 ..< 50]),
            MockResponse.json(makeErrorResponse(status: 500, name: "Error", message: "Down"), statusCode: 500),
            notes(ids[100...]),
        ])
        let service = makeLiveService(transport: mock, configuration: approvedReadConfig())
        let papers = try await service.papers(ids: ids)
        #expect(Set(papers.map(\.id)) == Set(ids[0 ..< 50] + ids[100...]))
        #expect(await mock.allRequests().count == 3)
    }

    @Test("A denied chunk falls back to per-paper reads that skip unreadable papers")
    func deniedChunkFallsBack() async throws {
        let forbidden = MockResponse.json(makeErrorResponse(status: 403, name: "ForbiddenError", message: "Forbidden"), statusCode: 403)
        let mock = MockTransport(responses: [forbidden, notes(["a"]), forbidden, notes(["c"])])
        let service = makeLiveService(transport: mock, configuration: approvedReadConfig())
        let papers = try await service.papers(ids: ["a", "b", "c"])
        #expect(papers.map(\.id) == ["a", "c"])
        #expect(await mock.allRequests().count == 4)
    }
}
