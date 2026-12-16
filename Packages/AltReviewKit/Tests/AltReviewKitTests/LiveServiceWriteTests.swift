@testable import AltReviewKit
import Foundation
import OpenAPIRuntime
import Testing

@Suite("Live OpenReview writes with mocked transport")
struct LiveServiceWriteTests {
    private struct Edit: Decodable {
        struct Note: Decodable {
            let forum: String?
            let replyto: String?
            let readers: [String]?
            let content: [String: OpenAPIObjectContainer]?

            func text(_ key: String) -> String? {
                (content?[key]?.value["value"] ?? nil) as? String
            }
        }

        let invitation: String
        let signatures: [String]?
        let note: Note?
    }

    private func decodeEdit(_ data: Data?) throws -> Edit {
        try JSONDecoder().decode(Edit.self, from: #require(data))
    }

    @Test("Live reply preview and confirm send an official note edit once")
    func replyFlow() async throws {
        let invitation = makeReplyInvitationJSON()
        let mock = MockTransport(responses: [
            MockResponse.json(makeInvitationsResponse([invitation])),
            MockResponse.json(makeEditResponse(id: "edit-1")),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedWriteConfig()
        )
        let audience = WriteAudience(
            identifier: "LiveVenue/Submission1/-/Official_Comment",
            displayName: "Official Comment",
            detail: "Visible to everyone."
        )
        let preview = try await service.prepareReply(
            ReplyDraft(forumID: "paper-1", body: "A live reply", audience: audience)
        )
        #expect(preview.kind == .reply)
        #expect(!preview.isMock)
        #expect(preview.audience == audience)
        #expect(preview.warnings.contains { $0.contains("Live OpenReview") })
        let receipt = try await service.confirmReply(preview)
        #expect(receipt.id == "edit-1")
        #expect(receipt.kind == .reply)
        #expect(!receipt.isMock)
        #expect(receipt.message.contains("OpenReview"))
        let requests = await mock.allRequests()
        #expect(requests.count == 2)
        #expect(requests[0].operationID == "getInvitations")
        let editRequest = requests[1]
        #expect(editRequest.operationID == "createNoteEdit")
        #expect(editRequest.method == "POST")
        #expect(editRequest.path == "/notes/edits")
        #expect(editRequest.cookie == "openreview.accessToken=sample-token")
        let edit = try decodeEdit(editRequest.body)
        #expect(edit.invitation == audience.identifier)
        #expect(edit.note?.text("comment") == "A live reply")
        #expect(edit.note?.readers == ["everyone"])
        #expect(edit.signatures == ["~Viewer1"])
        #expect(edit.note?.forum == "paper-1")
        #expect(edit.note?.replyto == "paper-1")
        let replay = try await service.confirmReply(preview)
        #expect(replay.id == receipt.id)
        #expect(await mock.allRequests().count == 2)
    }

    @Test("Live reply writes are not retried on server failure")
    func replyNoRetry() async throws {
        let invitation = makeReplyInvitationJSON()
        let failure = makeErrorResponse(
            status: 503,
            name: "ServiceUnavailable",
            message: "Busy"
        )
        let mock = MockTransport(responses: [
            MockResponse.json(makeInvitationsResponse([invitation])),
            MockResponse.json(failure, statusCode: 503),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedWriteConfig(),
            retryPolicy: RetryPolicy(maxAttempts: 3, sleep: { _ in })
        )
        let audience = WriteAudience(
            identifier: "LiveVenue/Submission1/-/Official_Comment",
            displayName: "Official Comment",
            detail: "Visible to everyone."
        )
        let preview = try await service.prepareReply(
            ReplyDraft(forumID: "paper-1", body: "A live reply", audience: audience)
        )
        await expectAltReviewError(
            { _ = try await service.confirmReply(preview) },
            equals: .serverUnavailable
        )
        let requests = await mock.allRequests()
        #expect(requests.count == 2)
        #expect(requests[1].operationID == "createNoteEdit")
    }

    @Test("Live submission uploads attachments then sends one note edit")
    func submissionFlow() async throws {
        let group = makeGroupJSON(id: "LiveVenue")
        let invitation = makeSubmissionInvitationJSON()
        let mock = MockTransport(responses: [
            MockResponse.json(makeGroupResponse([group])),
            MockResponse.json(makeInvitationsResponse([invitation])),
            MockResponse.json(makeUploadResponse(url: "/attachment/live.pdf")),
            MockResponse.json(makeEditResponse(id: "edit-2")),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedWriteConfig()
        )
        let draft = liveSubmissionDraft()
        let preview = try await service.prepareSubmission(draft)
        #expect(preview.kind == .submission)
        #expect(!preview.isMock)
        #expect(preview.attachments.count == 1)
        #expect(preview.fields.first { $0.label == "Title" }?.value == "Live Synthetic")
        let receipt = try await service.confirmSubmission(preview)
        #expect(receipt.id == "edit-2")
        #expect(receipt.kind == .submission)
        #expect(!receipt.isMock)
        let requests = await mock.allRequests()
        #expect(requests.count == 4)
        #expect(requests[0].operationID == "getGroups")
        #expect(requests[1].operationID == "getInvitations")
        #expect(requests[2].operationID == "uploadAttachment")
        #expect(requests[2].method == "PUT")
        #expect(requests[2].path == "/attachment")
        #expect(requests[2].body != nil)
        let editRequest = requests[3]
        #expect(editRequest.operationID == "createNoteEdit")
        #expect(editRequest.method == "POST")
        let edit = try decodeEdit(editRequest.body)
        #expect(edit.invitation == "LiveVenue/-/Submission")
        #expect(edit.note?.text("title") == "Live Synthetic")
        #expect(edit.note?.text("pdf") == "/attachment/live.pdf")
        #expect(edit.note?.text("consent") == "I agree")
        #expect(edit.note?.readers == ["everyone"])
        let replay = try await service.confirmSubmission(preview)
        #expect(replay.id == receipt.id)
        #expect(await mock.allRequests().count == 4)
    }

    @Test("Live attachment upload failure prevents note creation")
    func uploadFailure() async throws {
        let group = makeGroupJSON(id: "LiveVenue")
        let invitation = makeSubmissionInvitationJSON()
        let mock = MockTransport(responses: [
            MockResponse.json(makeGroupResponse([group])),
            MockResponse.json(makeInvitationsResponse([invitation])),
            MockResponse.json(
                makeErrorResponse(
                    status: 503,
                    name: "ServiceUnavailable",
                    message: "Busy"
                ),
                statusCode: 503
            ),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedWriteConfig()
        )
        let preview = try await service.prepareSubmission(liveSubmissionDraft())
        await expectAltReviewError(
            { _ = try await service.confirmSubmission(preview) },
            equals: .serverUnavailable
        )
        let requests = await mock.allRequests()
        #expect(requests.count == 3)
        #expect(requests.last?.operationID == "uploadAttachment")
    }

    @Test("Live submission requires approval for uploads when attachments exist")
    func submissionApprovalGate() async {
        let mock = MockTransport(responses: [])
        let service = makeLiveService(
            transport: mock,
            configuration: ServiceConfiguration(
                liveReadsApproved: true,
                liveWritesApproved: true
            )
        )
        await expectCapabilityUnavailable(
            { _ = try await service.prepareSubmission(liveSubmissionDraft()) },
            feature: .attachments,
            state: .requiresOfficialApproval(
                reason: "Live attachment uploads require written official approval."
            )
        )
        #expect(await mock.allRequests().isEmpty)
    }

    private func liveSubmissionDraft() -> SubmissionDraft {
        let data = Data("%PDF-1.4 live synthetic".utf8)
        return SubmissionDraft(
            venueID: "LiveVenue",
            values: [
                "title": .text("Live Synthetic"),
                "abstract": .text("Live abstract."),
                "authors": .authors(["A. Author"]),
                "consent": .consent(true),
            ],
            attachments: [
                DraftAttachment(
                    fileName: "live.pdf",
                    contentType: "application/pdf",
                    byteCount: data.count,
                    data: data
                ),
            ]
        )
    }
}
