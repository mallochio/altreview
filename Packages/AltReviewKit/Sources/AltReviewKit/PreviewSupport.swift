import Foundation

/// The fields needed to build a write preview.
struct PreviewDraft: Sendable {
    /// The write kind.
    let kind: WriteKind
    /// The preview title.
    let title: String
    /// The preview summary.
    let summary: String
    /// The destination description.
    let destination: String
    /// The exact audience.
    let audience: WriteAudience
    /// The content fields.
    let fields: [PreviewField]
    /// The attachment previews.
    let attachments: [PreviewAttachment]
    /// The warnings.
    let warnings: [String]
    /// Whether the preview produces only a mock receipt.
    let isMock: Bool
}

/// Builds a public preview from internal values.
func makePreview(
    _ draft: PreviewDraft,
    now: Date,
    token: String,
    idempotencyKey: String,
    id: String
) -> WritePreview {
    WritePreview(
        id: id,
        kind: draft.kind,
        title: draft.title,
        summary: draft.summary,
        destination: draft.destination,
        audience: draft.audience,
        fields: draft.fields,
        attachments: draft.attachments,
        warnings: draft.warnings,
        confirmationToken: token,
        idempotencyKey: idempotencyKey,
        expiresAt: now.addingTimeInterval(15 * 60),
        isMock: draft.isMock
    )
}
