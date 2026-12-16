import Foundation
import OpenAPIRuntime
import OpenReviewAPI

/// Builds OpenReview write payloads for live actions.
enum LiveContentBuilder {
    /// Builds the content container for a reply.
    static func replyContent(
        body: String,
        invitation: ReplyInvitation
    ) throws -> OpenAPIObjectContainer {
        let fieldID: String = if invitation.fields.contains(where: { $0.id == "comment" }) {
            "comment"
        } else if let field = invitation.fields.first(where: {
            $0.kind == .longText || $0.kind == .singleLine
        }) {
            field.id
        } else {
            "comment"
        }
        return try makeContentContainer([fieldID: .string(body)])
    }

    /// Builds the content container for a submission.
    static func submissionContent(
        draft: SubmissionDraft,
        form: VenueForm,
        uploaded: [String: [String]]
    ) throws -> OpenAPIObjectContainer {
        var fields: [String: JSONValue] = [:]
        for field in form.fields {
            if let value = draft.values[field.id],
               let json = contentValue(for: value, field: field)
            {
                fields[field.id] = json
            }
        }
        for requirement in form.attachments {
            guard let urls = uploaded[requirement.id], !urls.isEmpty else {
                continue
            }
            fields[requirement.id] = urls.count == 1
                ? .string(urls[0])
                : .array(urls.map(JSONValue.string))
        }
        return try makeContentContainer(fields)
    }

    /// Builds a multipart upload request.
    static func uploadInput(
        data: Data,
        fileName: String,
        invitationID: String,
        fieldName: String
    ) -> Operations.UploadAttachment.Input {
        typealias Payload = Operations.UploadAttachment.Input.Body.MultipartFormPayload
        let file = Payload.file(
            MultipartPart(
                payload: .init(body: HTTPBody(data)),
                filename: fileName
            )
        )
        let name = Payload.name(
            MultipartPart(payload: .init(body: HTTPBody(fieldName)))
        )
        let invitation = Payload.invitationId(
            MultipartPart(payload: .init(body: HTTPBody(invitationID)))
        )
        let body = Operations.UploadAttachment.Input.Body.multipartForm(
            MultipartBody([file, name, invitation])
        )
        return Operations.UploadAttachment.Input(body: body)
    }

    /// Resolves simple reader templates for live replies.
    static func resolveReaders(
        _ readers: [String],
        forumID: String,
        replyToID: String
    ) throws -> [String] {
        if readers.isEmpty {
            return []
        }
        let resolved = readers.map { reader in
            reader
                .replacingOccurrences(of: "${forum_id}", with: forumID)
                .replacingOccurrences(of: "{forum_id}", with: forumID)
                .replacingOccurrences(of: "${replyto_id}", with: replyToID)
                .replacingOccurrences(of: "{replyto_id}", with: replyToID)
        }
        if resolved.contains(where: {
            $0.contains("${") || $0.contains("{$") || $0.contains("{{")
        }) {
            throw AltReviewError.invalidInput("Venue audience template could not be resolved locally.")
        }
        return resolved
    }

    /// Builds an OpenAPI content container.
    private static func makeContentContainer(
        _ fields: [String: JSONValue]
    ) throws -> OpenAPIObjectContainer {
        let result: [String: (any Sendable)?] = fields.mapValues { ["value": sendableValue(from: $0)] }
        do {
            return try OpenAPIObjectContainer(unvalidatedValue: result)
        } catch {
            throw AltReviewError.invalidInput("Could not encode OpenReview content.")
        }
    }

    /// Maps a draft field value to JSON.
    private static func contentValue(
        for value: FieldValue,
        field: VenueFormField
    ) -> JSONValue? {
        switch value {
        case let .text(text):
            return .string(text)
        case let .choices(values):
            if field.kind == .singleChoice {
                return values.first.map(JSONValue.string)
            }
            return .array(values.map(JSONValue.string))
        case let .authors(values):
            return .array(values.map(JSONValue.string))
        case let .consent(flag):
            guard flag else {
                return nil
            }
            return .string(field.choices.first ?? "true")
        }
    }

    /// Converts a JSON value into an OpenAPI sendable value.
    private static func sendableValue(from value: JSONValue) -> (any Sendable)? {
        switch value {
        case let .string(text):
            return text
        case let .number(number):
            if number.rounded() == number {
                return Int(number)
            }
            return number
        case let .bool(flag):
            return flag
        case let .array(values):
            return values.map { sendableValue(from: $0) }
        case let .object(object):
            return object.mapValues { sendableValue(from: $0) }
        case .null:
            return nil
        }
    }
}
