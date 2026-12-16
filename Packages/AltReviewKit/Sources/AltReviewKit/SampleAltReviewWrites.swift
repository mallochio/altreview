import Foundation

extension SampleAltReviewService {
    /// Prepares a sample reply preview.
    func prepareReply(_ draft: ReplyDraft) async throws -> WritePreview {
        let body = draft.body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !body.isEmpty else {
            throw AltReviewError.invalidInput("Reply body is required.")
        }
        guard let paper = SampleFixtures.paper(id: draft.forumID) else {
            throw AltReviewError.invalidInput("Unknown forum identifier.")
        }
        guard SampleFixtures.replyAudiences(forumID: draft.forumID).contains(draft.audience) else {
            throw AltReviewError.invalidInput("Choose a reply audience.")
        }
        try validateParent(of: draft)
        var fields = [PreviewField(label: "Reply", value: draft.body)]
        if let parentID = draft.parentID {
            fields.insert(PreviewField(label: "Parent", value: parentID), at: 0)
        }
        let previewDraft = PreviewDraft(
            kind: .reply,
            title: "Reply to \(paper.title)",
            summary: "Reply to \(paper.title)",
            destination: paper.title,
            audience: draft.audience,
            fields: fields,
            attachments: [],
            warnings: ["Sample mode: nothing will be sent to OpenReview."],
            isMock: true
        )
        let preview = makeSamplePreview(previewDraft)
        await ledger.store(preview: preview, payload: .reply(draft, invitation: nil))
        return preview
    }

    /// Checks that a reply's parent belongs to the draft's sample forum.
    private func validateParent(of draft: ReplyDraft) throws {
        guard let parentID = draft.parentID else { return }
        guard CommentTree.contains(id: parentID, in: currentDiscussion(forumID: draft.forumID)) else {
            throw AltReviewError.invalidInput("Unknown parent comment.")
        }
    }

    /// Confirms a sample reply and adds a mock comment to the overlay.
    func confirmReply(_ preview: WritePreview) async throws -> WriteReceipt {
        let started = try await ledger.beginConfirmation(
            preview: preview,
            expectedKind: .reply,
            now: now()
        )
        switch started {
        case let .replayed(receipt):
            return receipt
        case let .execute(payload):
            return try await executeReply(preview: preview, payload: payload)
        }
    }

    /// Prepares a sample submission preview.
    func prepareSubmission(_ draft: SubmissionDraft) async throws -> WritePreview {
        guard let venue = SampleFixtures.venue(id: draft.venueID), venue.acceptsSubmissions else {
            throw AltReviewError.capabilityUnavailable(.submissionForm, .unsupported(reason: "This venue does not accept sample submissions."))
        }
        guard let form = SampleFixtures.form(venueID: draft.venueID) else {
            throw AltReviewError.capabilityUnavailable(.submissionForm, .unsupported(reason: "No sample form exists for this venue."))
        }
        let fields = try SubmissionValidator.validate(draft: draft, form: form)
        let attachments = try AttachmentValidator.validate(attachments: draft.attachments, requirements: form.attachments)
        let audience = WriteAudience(
            identifier: "submission:\(venue.id)",
            displayName: form.audienceSummary,
            detail: "Venue submission audience for \(venue.name)."
        )
        let previewDraft = PreviewDraft(
            kind: .submission,
            title: "Submit to \(venue.name)",
            summary: "\(fields.count) fields and \(attachments.count) attachments",
            destination: venue.name,
            audience: audience,
            fields: fields,
            attachments: attachments,
            warnings: ["Sample mode: nothing will be sent or uploaded to OpenReview."],
            isMock: true
        )
        let preview = makeSamplePreview(previewDraft)
        await ledger.store(preview: preview, payload: .submission(draft, form: nil, readers: []))
        return preview
    }

    /// Confirms a sample submission without side effects.
    func confirmSubmission(_ preview: WritePreview) async throws -> WriteReceipt {
        let started = try await ledger.beginConfirmation(
            preview: preview,
            expectedKind: .submission,
            now: now()
        )
        switch started {
        case let .replayed(receipt):
            return receipt
        case let .execute(payload):
            guard case .submission = payload else {
                await ledger.abort(preview: preview)
                throw AltReviewError.confirmationInvalid
            }
            let receipt = WriteReceipt(
                id: "receipt-\(makeID())",
                kind: .submission,
                acceptedAt: now(),
                destination: preview.destination,
                audience: preview.audience,
                idempotencyKey: preview.idempotencyKey,
                isMock: true,
                message: "Sample mode: submission was not sent or uploaded to OpenReview."
            )
            await ledger.finish(preview: preview, receipt: receipt)
            return receipt
        }
    }

    /// Prepares a sample task completion preview.
    func prepareTaskCompletion(taskID: String) async throws -> WritePreview {
        guard let task = currentTasks().first(where: { $0.id == taskID }) else {
            throw AltReviewError.invalidInput("Unknown task identifier.")
        }
        guard !task.isCompleted else {
            throw AltReviewError.invalidInput("Task is already completed.")
        }
        let audience = WriteAudience(
            identifier: "local:sample",
            displayName: "Local sample task",
            detail: "Completes a synthetic task on this device only."
        )
        let previewDraft = PreviewDraft(
            kind: .taskCompletion,
            title: "Complete \(task.title)",
            summary: task.title,
            destination: "Sample tasks",
            audience: audience,
            fields: [
                PreviewField(label: "Task", value: task.title),
                PreviewField(label: "Paper", value: task.paperTitle ?? "None"),
            ],
            attachments: [],
            warnings: ["Sample mode: no live task completion is sent."],
            isMock: true
        )
        let preview = makeSamplePreview(previewDraft)
        await ledger.store(preview: preview, payload: .taskCompletion(taskID: taskID))
        return preview
    }

    /// Confirms a sample task completion locally.
    func confirmTaskCompletion(_ preview: WritePreview) async throws -> WriteReceipt {
        let started = try await ledger.beginConfirmation(
            preview: preview,
            expectedKind: .taskCompletion,
            now: now()
        )
        switch started {
        case let .replayed(receipt):
            return receipt
        case let .execute(payload):
            guard case let .taskCompletion(taskID) = payload else {
                await ledger.abort(preview: preview)
                throw AltReviewError.confirmationInvalid
            }
            taskOverlays[taskID] = true
            let receipt = WriteReceipt(
                id: "receipt-\(makeID())",
                kind: .taskCompletion,
                acceptedAt: now(),
                destination: preview.destination,
                audience: preview.audience,
                idempotencyKey: preview.idempotencyKey,
                isMock: true,
                message: "Sample mode: task completion was recorded locally only."
            )
            await ledger.finish(preview: preview, receipt: receipt)
            return receipt
        }
    }

    /// Executes a confirmed reply and records its mock comment.
    private func executeReply(
        preview: WritePreview,
        payload: PreparedPayload
    ) async throws -> WriteReceipt {
        guard case let .reply(draft, _) = payload else {
            await ledger.abort(preview: preview)
            throw AltReviewError.confirmationInvalid
        }
        let createdAt = now()
        let reply = CommentNode(
            id: "mock-\(makeID())",
            forumID: draft.forumID,
            parentID: draft.parentID,
            author: "You (sample)",
            body: draft.body,
            createdAt: createdAt,
            isMock: true
        )
        do {
            try recordReply(reply)
        } catch {
            await ledger.abort(preview: preview, allowRetry: true)
            throw AltReviewError.invalidInput("Could not save the sample reply on this device.")
        }
        return await finishReply(preview, at: createdAt)
    }

    /// Records and returns a receipt only after the mock reply has been saved.
    private func finishReply(_ preview: WritePreview, at createdAt: Date) async -> WriteReceipt {
        let receipt = WriteReceipt(
            id: "receipt-\(makeID())",
            kind: .reply,
            acceptedAt: createdAt,
            destination: preview.destination,
            audience: preview.audience,
            idempotencyKey: preview.idempotencyKey,
            isMock: true,
            message: "Sample mode: reply was not sent to OpenReview."
        )
        await ledger.finish(preview: preview, receipt: receipt)
        return receipt
    }
}
