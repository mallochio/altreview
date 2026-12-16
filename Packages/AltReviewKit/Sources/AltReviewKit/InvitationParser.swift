import Foundation
import OpenReviewAPI

/// A parsed invitation template shared by submissions and replies.
struct ParsedTemplate: Sendable {
    /// The invitation identifier.
    let invitationID: String
    /// The human-readable form title.
    let title: String
    /// The form instructions.
    let instructions: String
    /// The ordered fields.
    let fields: [VenueFormField]
    /// The ordered attachment requirements.
    let attachments: [AttachmentRequirement]
    /// The default note readers.
    let defaultReaders: [String]
    /// The default note writers.
    let defaultWriters: [String]
    /// The default note signatures.
    let defaultSignatures: [String]
    /// The optional due date.
    let dueDate: Date?
    /// The optional expiration date.
    let expirationDate: Date?
}

/// A reply invitation with its audience and form.
struct ReplyInvitation: Sendable {
    /// The invitation identifier.
    let invitationID: String
    /// The forum identifier.
    let forumID: String
    /// The selectable audience.
    let audience: WriteAudience
    /// The ordered fields.
    let fields: [VenueFormField]
    /// The attachment requirements.
    let attachments: [AttachmentRequirement]
    /// The default note readers.
    let defaultReaders: [String]
    /// The default note writers.
    let defaultWriters: [String]
    /// The default note signatures.
    let defaultSignatures: [String]
    /// The optional due date.
    let dueDate: Date?
}

/// Parses generated OpenReview invitations into public forms.
enum InvitationParser {
    /// Parses an invitation template.
    static func parseTemplate(_ invitation: Components.Schemas.Invitation) -> ParsedTemplate? {
        guard let id = invitation.id?.value1,
              !id.isEmpty,
              let editContainer = invitation.edit?.value1
        else {
            return nil
        }
        let edit = JSONValue.from(editContainer)
        guard let editObject = edit.objectValue,
              let note = editObject["note"]?.objectValue
        else {
            return nil
        }
        let content = note["content"]?.objectValue ?? [:]
        let parsed = FormFieldParser.parse(content: content)
        let invitationName = id.split(separator: "/").last.map(String.init) ?? id
        let title = humanLabel(invitationName)
        let description = descriptionString(from: invitation.description)
        let instructions = description?.isEmpty == false
            ? description ?? ""
            : "Complete the required fields for \(title)."
        return ParsedTemplate(
            invitationID: id,
            title: title,
            instructions: instructions,
            fields: parsed.fields,
            attachments: parsed.attachments,
            defaultReaders: stringArray(note["readers"]),
            defaultWriters: stringArray(note["writers"]),
            defaultSignatures: stringArray(editObject["signatures"]),
            dueDate: date(from: invitation.duedate),
            expirationDate: date(from: invitation.expdate)
        )
    }

    /// Builds a public venue submission form.
    static func venueForm(
        invitation: Components.Schemas.Invitation,
        venueID: String
    ) -> VenueForm? {
        guard let template = parseTemplate(invitation) else {
            return nil
        }
        return VenueForm(
            id: template.invitationID,
            venueID: venueID,
            title: template.title,
            instructions: template.instructions,
            fields: template.fields,
            attachments: template.attachments,
            audienceSummary: audienceSummary(readers: template.defaultReaders)
        )
    }

    /// Builds a reply invitation for a forum.
    static func replyInvitation(
        _ invitation: Components.Schemas.Invitation,
        forumID: String
    ) -> ReplyInvitation? {
        guard let template = parseTemplate(invitation) else {
            return nil
        }
        let audience = WriteAudience(
            identifier: template.invitationID,
            displayName: template.title,
            detail: audienceSummary(readers: template.defaultReaders)
        )
        return ReplyInvitation(
            invitationID: template.invitationID,
            forumID: forumID,
            audience: audience,
            fields: template.fields,
            attachments: template.attachments,
            defaultReaders: template.defaultReaders,
            defaultWriters: template.defaultWriters,
            defaultSignatures: template.defaultSignatures,
            dueDate: template.dueDate
        )
    }

    /// Returns the public audience summary for readers.
    static func audienceSummary(readers: [String]) -> String {
        let lower = readers.map { $0.lowercased() }
        if lower.contains("everyone") || lower.contains("all") {
            return "Visible to everyone."
        }
        if readers.isEmpty {
            return "Visible according to the venue invitation."
        }
        return "Visible to \(readers.joined(separator: ", "))."
    }

    /// Extracts the invitation description string.
    private static func descriptionString(
        from description: Components.Schemas.InstructionsAndDescriptionSchema?
    ) -> String? {
        if let value = description?.value1 {
            return value
        }
        return description?.value2?.param?.const?.value1
    }

    /// Extracts a string array from an edit template value.
    private static func stringArray(_ value: JSONValue?) -> [String] {
        guard let value else {
            return []
        }
        if let array = value.arrayValue {
            return array.compactMap(\.stringValue)
        }
        if let string = value.stringValue {
            return [string]
        }
        return []
    }

    /// Converts a generated date schema to a date.
    private static func date(from schema: Components.Schemas.DateSchema?) -> Date? {
        guard let schema else {
            return nil
        }
        if let milliseconds = schema.value1 {
            return Date(timeIntervalSince1970: Double(milliseconds) / 1000)
        }
        if let text = schema.value2 {
            return ISO8601DateFormatter().date(from: text)
        }
        return nil
    }

    /// Converts an invitation name into a display label.
    private static func humanLabel(_ key: String) -> String {
        let spaced = key.replacingOccurrences(of: "_", with: " ")
        switch spaced.lowercased() {
        case "pdf":
            return "PDF"
        case "authorids":
            return "Authors"
        default:
            guard let first = spaced.first else {
                return spaced
            }
            return String(first).uppercased() + spaced.dropFirst()
        }
    }
}
