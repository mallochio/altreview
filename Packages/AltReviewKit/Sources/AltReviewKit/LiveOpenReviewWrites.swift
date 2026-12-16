import Foundation
import OpenReviewAPI

extension LiveOpenReviewService {
    /// Prepares a live reply preview.
    func prepareReply(_ draft: ReplyDraft) async throws -> WritePreview {
        try require(.reply)
        let body = draft.body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !body.isEmpty else {
            throw AltReviewError.invalidInput("Reply body is required.")
        }
        let invitations = try await fetchReplyInvitations(forumID: draft.forumID)
        guard let invitation = invitations.first(where: {
            $0.audience == draft.audience
        }) else {
            throw AltReviewError.invalidInput("Choose a reply audience.")
        }
        if let parentID = draft.parentID {
            try await validateParent(id: parentID, forumID: draft.forumID)
        }
        var fields = [PreviewField(label: "Reply", value: draft.body)]
        if let parentID = draft.parentID {
            fields.insert(PreviewField(label: "Parent", value: parentID), at: 0)
        }
        let previewDraft = PreviewDraft(
            kind: .reply,
            title: "Reply to forum \(draft.forumID)",
            summary: "Reply to forum \(draft.forumID)",
            destination: "Forum \(draft.forumID)",
            audience: draft.audience,
            fields: fields,
            attachments: [],
            warnings: ["Live OpenReview reply: confirm to send this reply to the forum."],
            isMock: false
        )
        let preview = makeLivePreview(previewDraft)
        await ledger.store(
            preview: preview,
            payload: .reply(draft, invitation: invitation)
        )
        return preview
    }

    /// Confirms and sends a live reply.
    func confirmReply(_ preview: WritePreview) async throws -> WriteReceipt {
        try require(.reply)
        let started = try await ledger.beginConfirmation(
            preview: preview,
            expectedKind: .reply,
            now: now()
        )
        switch started {
        case let .replayed(receipt):
            return receipt
        case let .execute(payload):
            guard case let .reply(draft, invitation) = payload,
                  let invitation
            else {
                await ledger.abort(preview: preview)
                throw AltReviewError.confirmationInvalid
            }
            do {
                let receipt = try await submitReply(
                    preview: preview,
                    draft: draft,
                    invitation: invitation
                )
                await ledger.finish(preview: preview, receipt: receipt)
                return receipt
            } catch {
                await ledger.abort(preview: preview)
                throw error
            }
        }
    }

    /// Prepares a live submission preview.
    func prepareSubmission(_ draft: SubmissionDraft) async throws -> WritePreview {
        try require(.submission)
        if !draft.attachments.isEmpty {
            try require(.attachments)
        }
        let loaded = try await loadVenueSubmission(venueID: draft.venueID)
        let fields = try SubmissionValidator.validate(
            draft: draft,
            form: loaded.form
        )
        let attachments = try AttachmentValidator.validate(
            attachments: draft.attachments,
            requirements: loaded.form.attachments
        )
        let audience = WriteAudience(
            identifier: "submission:\(loaded.form.venueID)",
            displayName: loaded.form.audienceSummary,
            detail: "Venue submission audience for \(loaded.form.venueID)."
        )
        let previewDraft = PreviewDraft(
            kind: .submission,
            title: "Submit to \(loaded.form.title)",
            summary: "\(fields.count) fields and \(attachments.count) attachments",
            destination: loaded.form.title,
            audience: audience,
            fields: fields,
            attachments: attachments,
            warnings: [
                "Live OpenReview submission: confirm to send this submission and upload attachments.",
                "This action sends data to OpenReview.",
            ],
            isMock: false
        )
        let preview = makeLivePreview(previewDraft)
        await ledger.store(
            preview: preview,
            payload: .submission(
                draft,
                form: loaded.form,
                readers: loaded.readers
            )
        )
        return preview
    }

    /// Confirms and sends a live submission.
    func confirmSubmission(_ preview: WritePreview) async throws -> WriteReceipt {
        try require(.submission)
        if !preview.attachments.isEmpty {
            try require(.attachments)
        }
        let started = try await ledger.beginConfirmation(
            preview: preview,
            expectedKind: .submission,
            now: now()
        )
        switch started {
        case let .replayed(receipt):
            return receipt
        case let .execute(payload):
            guard case let .submission(draft, form, readers) = payload,
                  let form
            else {
                await ledger.abort(preview: preview)
                throw AltReviewError.confirmationInvalid
            }
            do {
                let receipt = try await submitSubmission(
                    preview: preview,
                    draft: draft,
                    form: form,
                    readers: readers
                )
                await ledger.finish(preview: preview, receipt: receipt)
                return receipt
            } catch {
                await ledger.abort(preview: preview)
                throw error
            }
        }
    }

    /// Reports that live task completion is unsupported.
    func prepareTaskCompletion(taskID _: String) async throws -> WritePreview {
        throw AltReviewError.capabilityUnavailable(
            .liveTaskSync,
            .unsupported(reason: "OpenReview documents no task endpoint; tasks are a web UI concept.")
        )
    }

    /// Reports that live task completion is unsupported.
    func confirmTaskCompletion(
        _: WritePreview
    ) async throws -> WriteReceipt {
        throw AltReviewError.capabilityUnavailable(
            .liveTaskSync,
            .unsupported(reason: "OpenReview documents no task endpoint; tasks are a web UI concept.")
        )
    }

    /// Builds a live preview with a fresh token, key, identifier, and expiry.
    private func makeLivePreview(_ draft: PreviewDraft) -> WritePreview {
        makePreview(
            draft,
            now: now(),
            token: makeToken(),
            idempotencyKey: makeKey(),
            id: "preview-\(makeID())"
        )
    }

    /// Validates a live reply parent note.
    private func validateParent(id: String, forumID: String) async throws {
        guard let parent = try await fetchNote(id: id),
              parent.redacted(by: viewer) != nil,
              parent.forum == forumID || parent.id == forumID
        else {
            throw AltReviewError.invalidInput("Unknown parent comment.")
        }
    }

    /// Sends a reply edit to OpenReview.
    private func submitReply(
        preview: WritePreview,
        draft: ReplyDraft,
        invitation: ReplyInvitation
    ) async throws -> WriteReceipt {
        let content = try LiveContentBuilder.replyContent(
            body: draft.body,
            invitation: invitation
        )
        let replyToID = draft.parentID ?? draft.forumID
        let readers = try LiveContentBuilder.resolveReaders(
            invitation.defaultReaders,
            forumID: draft.forumID,
            replyToID: replyToID
        )
        let signatures = [viewer.profileID]
        let note = Components.Schemas.NotePost(
            forum: draft.forumID,
            replyto: replyToID,
            content: content,
            readers: readers.isEmpty ? nil : .init(value1: readers),
            signatures: .init(value1: signatures)
        )
        let edit = Components.Schemas.NoteEditPost(
            invitation: invitation.invitationID,
            signatures: signatures,
            note: note
        )
        let acceptedAt = now()
        let editID = try await createNoteEdit(edit)
        return WriteReceipt(
            id: editID,
            kind: .reply,
            acceptedAt: acceptedAt,
            destination: preview.destination,
            audience: preview.audience,
            idempotencyKey: preview.idempotencyKey,
            isMock: false,
            message: "Reply submitted to OpenReview."
        )
    }

    /// Uploads attachments and sends a submission edit.
    private func submitSubmission(
        preview: WritePreview,
        draft: SubmissionDraft,
        form: VenueForm,
        readers: [String]
    ) async throws -> WriteReceipt {
        let uploaded = try await uploadAttachments(draft: draft, form: form)
        let content = try LiveContentBuilder.submissionContent(
            draft: draft,
            form: form,
            uploaded: uploaded
        )
        let signatures = [viewer.profileID]
        let note = Components.Schemas.NotePost(
            content: content,
            readers: readers.isEmpty ? nil : .init(value1: readers),
            signatures: .init(value1: signatures)
        )
        let edit = Components.Schemas.NoteEditPost(
            invitation: form.id,
            signatures: signatures,
            note: note
        )
        let acceptedAt = now()
        let editID = try await createNoteEdit(edit)
        return WriteReceipt(
            id: editID,
            kind: .submission,
            acceptedAt: acceptedAt,
            destination: preview.destination,
            audience: preview.audience,
            idempotencyKey: preview.idempotencyKey,
            isMock: false,
            message: "Submission sent to OpenReview."
        )
    }

    /// Uploads all draft attachments sequentially.
    private func uploadAttachments(
        draft: SubmissionDraft,
        form: VenueForm
    ) async throws -> [String: [String]] {
        guard !draft.attachments.isEmpty else {
            return [:]
        }
        let assignments = try AttachmentValidator.assignments(
            attachments: draft.attachments,
            requirements: form.attachments
        )
        var uploaded: [String: [String]] = [:]
        for assignment in assignments {
            let input = LiveContentBuilder.uploadInput(
                data: assignment.attachment.data,
                fileName: assignment.attachment.fileName,
                invitationID: form.id,
                fieldName: assignment.requirement.id
            )
            let url = try await upload(input)
            uploaded[assignment.requirement.id, default: []].append(url)
        }
        return uploaded
    }

    /// Sends one attachment upload.
    private func upload(
        _ input: Operations.UploadAttachment.Input
    ) async throws -> String {
        try await run {
            let output = try await client.uploadAttachment(input)
            switch output {
            case let .ok(response):
                let body = try response.body.json
                guard let url = body.url, !url.isEmpty else {
                    throw AltReviewError.malformedResponse
                }
                return url
            case let .undocumented(statusCode, _):
                throw APIErrorMapper.map(statusCode: statusCode, error: nil)
            }
        }
    }

    /// Sends one note edit and returns its identifier.
    private func createNoteEdit(
        _ edit: Components.Schemas.NoteEditPost
    ) async throws -> String {
        let input = Operations.CreateNoteEdit.Input(body: .json(edit))
        return try await run {
            let output = try await client.createNoteEdit(input)
            switch output {
            case let .ok(response):
                let body = try response.body.json
                guard let id = body.id, !id.isEmpty else {
                    throw AltReviewError.malformedResponse
                }
                return id
            case let .default(statusCode, response):
                throw APIErrorMapper.map(
                    statusCode: statusCode,
                    error: try? response.body.json
                )
            }
        }
    }
}
