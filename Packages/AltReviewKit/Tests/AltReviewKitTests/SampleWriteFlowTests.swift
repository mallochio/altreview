@testable import AltReviewKit
import Foundation
import Testing

@Suite("Sample write-shaped reply and task flows")
struct SampleWriteFlowTests {
    @Test("Reply prepare validates body, forum, and audience")
    func replyPrepareValidation() async throws {
        let service = try #require(AltReviewServiceFactory.make(mode: .sample) as? SampleAltReviewService)
        let forumID = "small-models-long-contexts"
        let audience = try await service.replyAudiences(forumID: forumID)[0]
        await expectAltReviewError(
            { _ = try await service.prepareReply(
                ReplyDraft(forumID: forumID, body: "   ", audience: audience)
            ) },
            equals: .invalidInput("Reply body is required.")
        )
        await expectAltReviewError(
            { _ = try await service.prepareReply(
                ReplyDraft(forumID: "missing", body: "Hello", audience: audience)
            ) },
            equals: .invalidInput("Unknown forum identifier.")
        )
        let invalidAudience = WriteAudience(
            identifier: "invalid",
            displayName: "Invalid",
            detail: "Not offered by this forum."
        )
        await expectAltReviewError(
            { _ = try await service.prepareReply(
                ReplyDraft(forumID: forumID, body: "Hello", audience: invalidAudience)
            ) },
            equals: .invalidInput("Choose a reply audience.")
        )
    }

    @Test("Reply prepare previews exact content and audience")
    func replyPreparePreview() async throws {
        let service = try #require(AltReviewServiceFactory.make(mode: .sample) as? SampleAltReviewService)
        let forumID = "small-models-long-contexts"
        let audience = try await service.replyAudiences(forumID: forumID)[0]
        let preview = try await service.prepareReply(
            ReplyDraft(
                forumID: forumID,
                parentID: "\(forumID)-comment-1",
                body: "A careful sample reply.",
                audience: audience
            )
        )
        #expect(preview.kind == .reply)
        #expect(preview.isMock)
        #expect(preview.audience == audience)
        #expect(preview.fields.contains { $0.label == "Reply" && $0.value == "A careful sample reply." })
        #expect(preview.fields.contains { $0.label == "Parent" })
        #expect(!preview.confirmationToken.isEmpty)
        #expect(!preview.idempotencyKey.isEmpty)
        #expect(preview.warnings.contains { $0.contains("nothing will be sent") })
    }

    @Test("Reply confirm creates a mock comment, replays idempotently, and rejects reused tokens")
    func replyConfirmAndReplay() async throws {
        let service = try #require(AltReviewServiceFactory.make(mode: .sample) as? SampleAltReviewService)
        let forumID = "small-models-long-contexts"
        let audience = try await service.replyAudiences(forumID: forumID)[1]
        let preview = try await service.prepareReply(
            ReplyDraft(forumID: forumID, parentID: "\(forumID)-comment-1", body: "Mock reply body", audience: audience)
        )
        let receipt = try await service.confirmReply(preview)
        #expect(receipt.kind == .reply)
        #expect(receipt.isMock)
        #expect(receipt.audience == audience)
        #expect(receipt.idempotencyKey == preview.idempotencyKey)
        #expect(receipt.message.contains("not sent"))
        let firstTree = try await service.discussion(forumID: forumID).items
        let mockComments = flatten(firstTree).filter(\.isMock)
        #expect(mockComments.count == 1)
        #expect(mockComments[0].body == "Mock reply body")
        #expect(mockComments[0].parentID == "\(forumID)-comment-1")
        let replay = try await service.confirmReply(preview)
        #expect(replay.id == receipt.id)
        let secondTree = try await service.discussion(forumID: forumID).items
        #expect(flatten(secondTree).filter(\.isMock).count == 1)
        let consumed = copyPreview(preview, idempotencyKey: "different-key")
        await expectAltReviewError(
            { _ = try await service.confirmReply(consumed) },
            equals: .confirmationInvalid
        )
    }

    @Test("Sample papers report a reply count that includes confirmed nested replies")
    func replyCountFollowsConfirmedReplies() async throws {
        let service = AltReviewServiceFactory.make(mode: .sample)
        let forumID = "small-models-long-contexts"
        #expect(try await service.paper(id: forumID).replyCount == 4)
        let audience = try await service.replyAudiences(forumID: forumID)[1]
        let draft = ReplyDraft(forumID: forumID, parentID: "\(forumID)-comment-1", body: "Nested reply", audience: audience)
        _ = try await service.confirmReply(service.prepareReply(draft))
        #expect(try await service.paper(id: forumID).replyCount == 5)
        let feed = try await service.feed(FeedQuery(limit: 10)).items
        #expect(feed.first { $0.id == forumID }?.replyCount == 5)
    }

    @Test("Confirmed nested sample replies survive service recreation")
    func replyRestoration() async throws {
        let file = FileManager.default.temporaryDirectory
            .appendingPathComponent("altreview-\(UUID().uuidString).json")
        let service = AltReviewServiceFactory.make(mode: .sample, sampleRepliesFile: file)
        let forumID = "small-models-long-contexts"
        let parentID = "\(forumID)-comment-1"
        let audience = try await service.replyAudiences(forumID: forumID)[1]
        let draft = ReplyDraft(forumID: forumID, parentID: parentID, body: "Synthetic persisted reply", audience: audience)
        let preview = try await service.prepareReply(draft)
        _ = try await service.confirmReply(preview)

        let restored = AltReviewServiceFactory.make(mode: .sample, sampleRepliesFile: file)
        let tree = try await restored.discussion(forumID: forumID, cursor: nil).items
        let parent = try #require(flatten(tree).first { $0.id == parentID })
        let replies = parent.replies.filter(\.isMock)
        #expect(replies.map(\.body) == ["Synthetic persisted reply"])
        let unrelated = try await restored.discussion(forumID: "what-makes-a-retrieval-good", cursor: nil).items
        #expect(flatten(unrelated).filter(\.isMock).isEmpty)
    }

    @Test("Confirm rejects unknown tokens, wrong kinds, and expired previews")
    func confirmationRejections() async throws {
        let clock = TestClock(SampleDates.utc(2026, 6, 1))
        let service = SampleAltReviewService(now: { clock.now })
        let forumID = "small-models-long-contexts"
        let audience = try await service.replyAudiences(forumID: forumID)[0]
        let preview = try await service.prepareReply(
            ReplyDraft(forumID: forumID, body: "Reply", audience: audience)
        )
        let unknown = copyPreview(preview, token: "unknown-token")
        await expectAltReviewError(
            { _ = try await service.confirmReply(unknown) },
            equals: .confirmationInvalid
        )
        await expectAltReviewError(
            { _ = try await service.confirmSubmission(preview) },
            equals: .confirmationInvalid
        )
        clock.advance(16 * 60)
        await expectAltReviewError(
            { _ = try await service.confirmReply(preview) },
            equals: .previewExpired
        )
    }

    @Test("Confirmation and replay require the original preview and token")
    func originalPreviewRequired() async throws {
        let service = AltReviewServiceFactory.make(mode: .sample)
        let forumID = "small-models-long-contexts"
        let audience = try await service.replyAudiences(forumID: forumID)[0]
        let draft = ReplyDraft(forumID: forumID, body: "Original text", audience: audience)
        let preview = try await service.prepareReply(draft)
        let modified = copyPreview(preview, fields: [PreviewField(label: "Reply", value: "Different text")])
        await expectAltReviewError({ _ = try await service.confirmReply(modified) }, equals: .confirmationInvalid)

        let receipt = try await service.confirmReply(preview)
        let unknown = copyPreview(preview, token: "unknown-token")
        await expectAltReviewError({ _ = try await service.confirmReply(unknown) }, equals: .confirmationInvalid)
        #expect(try await service.confirmReply(preview) == receipt)
    }

    @Test("Concurrent duplicate confirms never create two replies")
    func concurrentConfirm() async throws {
        let service = try #require(AltReviewServiceFactory.make(mode: .sample) as? SampleAltReviewService)
        let forumID = "what-makes-a-retrieval-good"
        let audience = try await service.replyAudiences(forumID: forumID)[0]
        let preview = try await service.prepareReply(
            ReplyDraft(forumID: forumID, body: "Concurrent", audience: audience)
        )
        let first = Task { try await service.confirmReply(preview) }
        let second = Task { try await service.confirmReply(preview) }
        let firstResult = await first.result
        let secondResult = await second.result
        let receipts = [firstResult, secondResult].compactMap { try? $0.get() }
        let failures = [firstResult, secondResult].compactMap { result -> AltReviewError? in
            if case let .failure(error) = result {
                return error as? AltReviewError
            }
            return nil
        }
        #expect(!receipts.isEmpty)
        if receipts.count == 2 {
            #expect(receipts[0].id == receipts[1].id)
        }
        #expect(failures.allSatisfy { $0 == .duplicateRequest })
        let tree = try await service.discussion(forumID: forumID).items
        #expect(flatten(tree).filter(\.isMock).count == 1)
    }

    @Test("Task completion previews, confirms, updates overlay, and replays")
    func taskCompletion() async throws {
        let service = try #require(AltReviewServiceFactory.make(mode: .sample) as? SampleAltReviewService)
        let preview = try await service.prepareTaskCompletion(taskID: "t1")
        #expect(preview.kind == .taskCompletion)
        #expect(preview.isMock)
        #expect(preview.title.contains("Skim & annotate"))
        let receipt = try await service.confirmTaskCompletion(preview)
        #expect(receipt.kind == .taskCompletion)
        #expect(receipt.isMock)
        let tasks = try await service.tasks()
        #expect(tasks.first { $0.id == "t1" }?.isCompleted == true)
        let replay = try await service.confirmTaskCompletion(preview)
        #expect(replay.id == receipt.id)
        await expectAltReviewError(
            { _ = try await service.prepareTaskCompletion(taskID: "t1") },
            equals: .invalidInput("Task is already completed.")
        )
        await expectAltReviewError(
            { _ = try await service.prepareTaskCompletion(taskID: "missing") },
            equals: .invalidInput("Unknown task identifier.")
        )
    }
}

private func flatten(_ nodes: [CommentNode]) -> [CommentNode] {
    nodes.flatMap { [$0] + flatten($0.replies) }
}

private func copyPreview(
    _ preview: WritePreview,
    token: String? = nil,
    idempotencyKey: String? = nil,
    fields: [PreviewField]? = nil
) -> WritePreview {
    WritePreview(
        id: preview.id,
        kind: preview.kind,
        title: preview.title,
        summary: preview.summary,
        destination: preview.destination,
        audience: preview.audience,
        fields: fields ?? preview.fields,
        attachments: preview.attachments,
        warnings: preview.warnings,
        confirmationToken: token ?? preview.confirmationToken,
        idempotencyKey: idempotencyKey ?? preview.idempotencyKey,
        expiresAt: preview.expiresAt,
        isMock: preview.isMock
    )
}
