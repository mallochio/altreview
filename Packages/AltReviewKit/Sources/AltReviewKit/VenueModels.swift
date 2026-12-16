import Foundation

/// A conference or venue available for feed filtering and submission.
public struct Venue: Identifiable, Hashable, Codable, Sendable {
    /// The venue identifier.
    public let id: String
    /// The venue display name.
    public let name: String
    /// The short venue name.
    public let shortName: String?
    /// The venue group identifier.
    public let groupID: String
    /// The venue description.
    public let description: String?
    /// The submission deadline.
    public let submissionDeadline: Date?
    /// Whether the venue accepts submissions.
    public let acceptsSubmissions: Bool

    /// Creates a venue value.
    // swiftlint:disable:next function_parameter_count - reason: canonical public memberwise initializer from the spec
    public init(
        id: String,
        name: String,
        shortName: String? = nil,
        groupID: String,
        description: String? = nil,
        submissionDeadline: Date? = nil,
        acceptsSubmissions: Bool = false
    ) {
        self.id = id
        self.name = name
        self.shortName = shortName
        self.groupID = groupID
        self.description = description
        self.submissionDeadline = submissionDeadline
        self.acceptsSubmissions = acceptsSubmissions
    }
}

/// A venue-specific submission form.
public struct VenueForm: Identifiable, Hashable, Codable, Sendable {
    /// The form identifier.
    public let id: String
    /// The venue identifier.
    public let venueID: String
    /// The form title.
    public let title: String
    /// The form instructions.
    public let instructions: String
    /// The ordered form fields.
    public let fields: [VenueFormField]
    /// The attachment requirements.
    public let attachments: [AttachmentRequirement]
    /// The audience summary shown in previews.
    public let audienceSummary: String

    /// Creates a venue form.
    // swiftlint:disable:next function_parameter_count - reason: canonical public memberwise initializer from the spec
    public init(
        id: String,
        venueID: String,
        title: String,
        instructions: String,
        fields: [VenueFormField],
        attachments: [AttachmentRequirement],
        audienceSummary: String
    ) {
        self.id = id
        self.venueID = venueID
        self.title = title
        self.instructions = instructions
        self.fields = fields
        self.attachments = attachments
        self.audienceSummary = audienceSummary
    }
}

/// A field in a venue-specific submission form.
public struct VenueFormField: Identifiable, Hashable, Codable, Sendable {
    /// The field identifier used in submission values.
    public let id: String
    /// The human-readable field label.
    public let label: String
    /// Optional help text.
    public let helpText: String?
    /// The field input kind.
    public let kind: FieldKind
    /// Whether the field is required.
    public let isRequired: Bool
    /// The optional default value.
    public let defaultValue: String?
    /// The choices for choice fields.
    public let choices: [String]
    /// The maximum text length when limited.
    public let maxLength: Int?

    /// Creates a form field.
    // swiftlint:disable:next function_parameter_count - reason: canonical public memberwise initializer from the spec
    public init(
        id: String,
        label: String,
        helpText: String? = nil,
        kind: FieldKind,
        isRequired: Bool,
        defaultValue: String? = nil,
        choices: [String] = [],
        maxLength: Int? = nil
    ) {
        self.id = id
        self.label = label
        self.helpText = helpText
        self.kind = kind
        self.isRequired = isRequired
        self.defaultValue = defaultValue
        self.choices = choices
        self.maxLength = maxLength
    }
}

/// The input kind of a venue form field.
public enum FieldKind: String, Codable, Sendable, Hashable {
    /// A single-line text field.
    case singleLine
    /// A multi-line text field.
    case longText
    /// A single-choice field.
    case singleChoice
    /// A multiple-choice field.
    case multipleChoice
    /// An author list field.
    case authors
    /// A consent checkbox.
    case consent
}

/// A submitted or drafted form field value.
public enum FieldValue: Hashable, Codable, Sendable {
    /// A text value.
    case text(String)
    /// A multiple-choice value.
    case choices([String])
    /// An author list value.
    case authors([String])
    /// A consent value.
    case consent(Bool)

    /// The display text used in previews.
    public var displayText: String {
        switch self {
        case let .text(value):
            value
        case let .choices(values):
            values.joined(separator: ", ")
        case let .authors(values):
            values.joined(separator: ", ")
        case let .consent(value):
            value ? "Yes" : "No"
        }
    }
}

/// An attachment rule for a venue submission form.
public struct AttachmentRequirement: Identifiable, Hashable, Codable, Sendable {
    /// The attachment identifier.
    public let id: String
    /// The attachment label.
    public let label: String
    /// Whether the attachment is required.
    public let isRequired: Bool
    /// The allowed file extensions.
    public let allowedExtensions: [String]
    /// The maximum bytes per file.
    public let maxBytesPerFile: Int
    /// The maximum number of files.
    public let maxFileCount: Int
    /// Optional help text.
    public let helpText: String?

    /// Creates an attachment requirement.
    // swiftlint:disable:next function_parameter_count - reason: canonical public memberwise initializer from the spec
    public init(
        id: String,
        label: String,
        isRequired: Bool,
        allowedExtensions: [String],
        maxBytesPerFile: Int,
        maxFileCount: Int,
        helpText: String? = nil
    ) {
        self.id = id
        self.label = label
        self.isRequired = isRequired
        self.allowedExtensions = allowedExtensions
        self.maxBytesPerFile = maxBytesPerFile
        self.maxFileCount = maxFileCount
        self.helpText = helpText
    }
}
