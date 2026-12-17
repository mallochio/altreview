import Foundation

/// A local attachment selected for a draft submission.
public struct DraftAttachment: Identifiable, Hashable, Sendable {
    /// The attachment identifier.
    public let id = UUID()
    /// The venue form slot selected for this file, when specified.
    public let requirementID: String?
    /// The file name.
    public let fileName: String
    /// The declared content type.
    public let contentType: String
    /// The byte count.
    public let byteCount: Int
    /// The attachment bytes.
    public let data: Data

    /// Creates a draft attachment.
    public init(
        fileName: String,
        contentType: String,
        byteCount: Int,
        data: Data,
        requirementID: String? = nil
    ) {
        self.fileName = fileName
        self.contentType = contentType
        self.byteCount = byteCount
        self.data = data
        self.requirementID = requirementID
    }
}

/// A draft submission for a venue.
public struct SubmissionDraft: Hashable, Sendable {
    /// The venue identifier.
    public let venueID: String
    /// The form values keyed by field identifier.
    public var values: [String: FieldValue]
    /// The draft attachments.
    public var attachments: [DraftAttachment]

    /// Creates a submission draft.
    public init(
        venueID: String,
        values: [String: FieldValue] = [:],
        attachments: [DraftAttachment] = []
    ) {
        self.venueID = venueID
        self.values = values
        self.attachments = attachments
    }
}

/// The kind of write-shaped action.
public enum WriteKind: String, Codable, Sendable, Hashable {
    /// A threaded reply.
    case reply
    /// A venue submission.
    case submission
    /// A task completion.
    case taskCompletion
}

/// The audience of a write-shaped action.
public struct WriteAudience: Hashable, Codable, Sendable {
    /// The stable audience identifier.
    public let identifier: String
    /// The audience display name.
    public let displayName: String
    /// A longer audience description.
    public let detail: String

    /// Creates a write audience.
    public init(identifier: String, displayName: String, detail: String) {
        self.identifier = identifier
        self.displayName = displayName
        self.detail = detail
    }
}

/// A field shown in a write preview.
public struct PreviewField: Hashable, Codable, Sendable {
    /// The field label.
    public let label: String
    /// The field value.
    public let value: String

    /// Creates a preview field.
    public init(label: String, value: String) {
        self.label = label
        self.value = value
    }
}

/// An attachment shown in a write preview.
public struct PreviewAttachment: Hashable, Codable, Sendable {
    /// The file name.
    public let name: String
    /// The byte count.
    public let byteCount: Int
    /// The content type.
    public let contentType: String
    /// The venue form slot displayed alongside the file.
    public let requirementLabel: String?

    /// Creates a preview attachment.
    public init(name: String, byteCount: Int, contentType: String, requirementLabel: String? = nil) {
        self.name = name
        self.byteCount = byteCount
        self.contentType = contentType
        self.requirementLabel = requirementLabel
    }
}

/// A preview of a write-shaped action awaiting explicit confirmation.
public struct WritePreview: Identifiable, Hashable, Codable, Sendable {
    /// The preview identifier.
    public let id: String
    /// The write kind.
    public let kind: WriteKind
    /// The preview title.
    public let title: String
    /// The preview summary.
    public let summary: String
    /// The destination description.
    public let destination: String
    /// The exact audience.
    public let audience: WriteAudience
    /// The content fields.
    public let fields: [PreviewField]
    /// The attachments.
    public let attachments: [PreviewAttachment]
    /// The warnings shown before confirmation.
    public let warnings: [String]
    /// The single-use confirmation token.
    public let confirmationToken: String
    /// The idempotency key for replay handling.
    public let idempotencyKey: String
    /// The expiration date of the preview.
    public let expiresAt: Date
    /// Whether the preview produces only a mock receipt.
    public let isMock: Bool

    /// Creates a write preview.
    public init(
        id: String,
        kind: WriteKind,
        title: String,
        summary: String,
        destination: String,
        audience: WriteAudience,
        fields: [PreviewField],
        attachments: [PreviewAttachment],
        warnings: [String],
        confirmationToken: String,
        idempotencyKey: String,
        expiresAt: Date,
        isMock: Bool
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.summary = summary
        self.destination = destination
        self.audience = audience
        self.fields = fields
        self.attachments = attachments
        self.warnings = warnings
        self.confirmationToken = confirmationToken
        self.idempotencyKey = idempotencyKey
        self.expiresAt = expiresAt
        self.isMock = isMock
    }
}

/// A receipt returned after a confirmed write-shaped action.
public struct WriteReceipt: Identifiable, Hashable, Codable, Sendable {
    /// The receipt identifier.
    public let id: String
    /// The write kind.
    public let kind: WriteKind
    /// The acceptance date.
    public let acceptedAt: Date
    /// The destination description.
    public let destination: String
    /// The exact audience.
    public let audience: WriteAudience
    /// The idempotency key.
    public let idempotencyKey: String
    /// Whether this receipt is a sample mock receipt.
    public let isMock: Bool
    /// The result message.
    public let message: String

    /// Creates a write receipt.
    public init(
        id: String,
        kind: WriteKind,
        acceptedAt: Date,
        destination: String,
        audience: WriteAudience,
        idempotencyKey: String,
        isMock: Bool,
        message: String
    ) {
        self.id = id
        self.kind = kind
        self.acceptedAt = acceptedAt
        self.destination = destination
        self.audience = audience
        self.idempotencyKey = idempotencyKey
        self.isMock = isMock
        self.message = message
    }
}

/// A draft threaded reply.
public struct ReplyDraft: Hashable, Sendable {
    /// The forum identifier.
    public let forumID: String
    /// The optional parent comment identifier.
    public let parentID: String?
    /// The reply body.
    public let body: String
    /// The explicitly chosen audience.
    public let audience: WriteAudience

    /// Creates a reply draft.
    public init(forumID: String, parentID: String? = nil, body: String, audience: WriteAudience) {
        self.forumID = forumID
        self.parentID = parentID
        self.body = body
        self.audience = audience
    }
}
