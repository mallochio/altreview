import Foundation

/// The payload kept with a prepared preview until confirmation.
enum PreparedPayload: Sendable {
    /// A reply draft with an optional live invitation.
    case reply(ReplyDraft, invitation: ReplyInvitation?)
    /// A submission draft with an optional live form and readers.
    case submission(SubmissionDraft, form: VenueForm?, readers: [String])
    /// A reviewed mock submission, with no file bytes needed for confirmation.
    case sampleSubmission
    /// A task completion for the given task identifier.
    case taskCompletion(taskID: String)
}

/// A stored preview record.
struct PreviewRecord: Sendable {
    /// The preview returned to the caller.
    let preview: WritePreview
    /// The payload needed to execute the confirmation.
    var payload: PreparedPayload?
    /// Whether the single-use token was consumed.
    var isConsumed: Bool
}

/// The outcome of starting a confirmation.
enum ConfirmationStart: Sendable {
    /// Execute the payload and finish the ledger entry.
    case execute(PreparedPayload)
    /// Return the original receipt for an idempotency replay.
    case replayed(WriteReceipt)
}

/// Tracks preview tokens, idempotency keys, and single-use confirmation.
actor PreviewLedger {
    /// Preview records keyed by confirmation token.
    private var records: [String: PreviewRecord] = [:]
    /// Completed receipts keyed by idempotency key.
    private var receipts: [String: WriteReceipt] = [:]
    /// Idempotency keys currently being confirmed.
    private var inFlight: Set<String> = []

    /// Stores a prepared preview and its payload.
    func store(preview: WritePreview, payload: PreparedPayload) {
        records[preview.confirmationToken] = PreviewRecord(
            preview: preview,
            payload: payload,
            isConsumed: false
        )
    }

    /// Validates a confirmation and consumes its token or replays a receipt.
    func beginConfirmation(
        preview: WritePreview,
        expectedKind: WriteKind,
        now: Date
    ) throws -> ConfirmationStart {
        guard preview.kind == expectedKind,
              var record = records[preview.confirmationToken],
              record.preview == preview
        else {
            throw AltReviewError.confirmationInvalid
        }
        if let receipt = receipts[preview.idempotencyKey] {
            return .replayed(receipt)
        }
        guard !inFlight.contains(preview.idempotencyKey) else {
            throw AltReviewError.duplicateRequest
        }
        guard !record.isConsumed, let payload = record.payload else {
            throw AltReviewError.confirmationInvalid
        }
        guard now <= record.preview.expiresAt else {
            throw AltReviewError.previewExpired
        }
        record.isConsumed = true
        records[preview.confirmationToken] = record
        inFlight.insert(preview.idempotencyKey)
        return .execute(payload)
    }

    /// Records a completed receipt and releases the in-flight key.
    func finish(preview: WritePreview, receipt: WriteReceipt) {
        receipts[receipt.idempotencyKey] = receipt
        records[preview.confirmationToken]?.payload = nil
        inFlight.remove(preview.idempotencyKey)
    }

    /// Releases an in-flight key, allowing retry only for a known unapplied write.
    func abort(preview: WritePreview, allowRetry: Bool = false) {
        if allowRetry {
            records[preview.confirmationToken]?.isConsumed = false
        } else {
            records[preview.confirmationToken]?.payload = nil
        }
        inFlight.remove(preview.idempotencyKey)
    }
}
