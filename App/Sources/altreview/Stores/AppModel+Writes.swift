import AltReviewKit
import Foundation

extension AppModel {
    /// Loads reply audiences for a paper's forum.
    func replyAudiences(for paper: Paper) async throws -> [WriteAudience] {
        try await service.replyAudiences(forumID: paper.forumID ?? paper.id)
    }

    /// Loads the threaded discussion for a paper.
    func discussion(for paper: Paper) async throws -> [CommentNode] {
        let forumID = paper.forumID ?? paper.id
        let revision = modeRevision
        var comments: [CommentNode] = []
        var cursor: String?
        var visited: Set<String> = []
        repeat {
            let page = try await service.discussion(forumID: forumID, cursor: cursor)
            guard revision == modeRevision else { throw CancellationError() }
            try Task.checkCancellation()
            comments.append(contentsOf: page.items)
            cursor = page.nextCursor
            if let cursor, !visited.insert(cursor).inserted { throw AltReviewError.malformedResponse }
        } while cursor != nil
        replyCounts[forumID] = CommentNode.count(in: comments)
        return comments
    }

    /// Prepares a reply preview without sending anything.
    func prepareReply(
        paper: Paper,
        parentID: String?,
        body: String,
        audience: WriteAudience
    ) async throws -> WritePreview {
        let draft = ReplyDraft(
            forumID: paper.forumID ?? paper.id,
            parentID: parentID,
            body: body,
            audience: audience
        )
        return try await service.prepareReply(draft)
    }

    /// Confirms a prepared reply with in-flight duplicate protection.
    func confirmReply(_ preview: WritePreview) async throws -> WriteReceipt {
        try await confirm(preview) { preview in
            try await self.service.confirmReply(preview)
        }
    }

    /// Loads the submission form for a venue.
    func submissionForm(for venue: Venue) async throws -> VenueForm {
        try await service.submissionForm(venueID: venue.id)
    }

    /// Prepares a submission preview without sending anything.
    func prepareSubmission(_ draft: SubmissionDraft) async throws -> WritePreview {
        try await service.prepareSubmission(draft)
    }

    /// Confirms a prepared submission with in-flight duplicate protection.
    func confirmSubmission(_ preview: WritePreview) async throws -> WriteReceipt {
        try await confirm(preview) { preview in
            try await self.service.confirmSubmission(preview)
        }
    }

    /// Confirms a prepared live task completion.
    func confirmTaskCompletion(_ preview: WritePreview) async throws -> WriteReceipt {
        let revision = modeRevision
        let receipt = try await confirm(preview) { preview in
            try await self.service.confirmTaskCompletion(preview)
        }
        if revision == modeRevision { await loadTasks() }
        return receipt
    }

    /// Loads bounded PDF bytes for a paper.
    func paperPDF(for paper: Paper) async throws -> Data {
        try await service.paperPDF(id: paper.id)
    }

    /// Runs a confirmation operation once per idempotency key at a time.
    private func confirm(
        _ preview: WritePreview,
        operation: @escaping (WritePreview) async throws -> WriteReceipt
    ) async throws -> WriteReceipt {
        let key = preview.idempotencyKey
        guard !isClearingData, !inFlightConfirmations.contains(key) else {
            throw AltReviewError.duplicateRequest
        }
        inFlightConfirmations.insert(key)
        defer {
            inFlightConfirmations.remove(key)
        }
        return try await operation(preview)
    }
}
