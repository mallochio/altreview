import Foundation

/// The parsed fields and attachments from an invitation template.
struct ParsedFormFields: Sendable {
    /// The ordered form fields.
    let fields: [VenueFormField]
    /// The ordered attachment requirements.
    let attachments: [AttachmentRequirement]
}

/// One parsed template entry.
enum ParsedEntry: Sendable {
    /// A user-editable form field with its order.
    case field(Int, VenueFormField)
    /// An attachment requirement with its order.
    case attachment(Int, AttachmentRequirement)
}

/// Parses OpenReview v2 invitation content templates.
enum FormFieldParser {
    /// Parses a content dictionary into ordered fields and attachments.
    static func parse(content: [String: JSONValue]) -> ParsedFormFields {
        var fieldEntries: [(Int, VenueFormField)] = []
        var attachmentEntries: [(Int, AttachmentRequirement)] = []
        for (key, value) in content {
            guard let object = value.objectValue,
                  let entry = parseObject(key: key, object: object)
            else {
                continue
            }
            switch entry {
            case let .field(order, field):
                fieldEntries.append((order, field))
            case let .attachment(order, attachment):
                attachmentEntries.append((order, attachment))
            }
        }
        fieldEntries.sort { $0.0 == $1.0 ? $0.1.id < $1.1.id : $0.0 < $1.0 }
        attachmentEntries.sort { $0.0 == $1.0 ? $0.1.id < $1.1.id : $0.0 < $1.0 }
        return ParsedFormFields(
            fields: fieldEntries.map(\.1),
            attachments: attachmentEntries.map(\.1)
        )
    }

    /// Parses one content field object.
    private static func parseObject(key: String, object: [String: JSONValue]) -> ParsedEntry? {
        let order = object["order"]?.intValue ?? 0
        let valueObject = object["value"]?.objectValue
        let param = valueObject?["param"]?.objectValue
            ?? object["param"]?.objectValue
            ?? [:]
        guard !param.isEmpty || valueObject != nil else {
            return nil
        }
        let description = object["description"]?.stringValue ?? ""
        let type = param["type"]?.stringValue ?? object["type"]?.stringValue ?? ""
        let optional = param["optional"]?.boolValue
            ?? object["required"]?.boolValue.map { !$0 }
            ?? false
        let required = !optional
        if type == "file" {
            return .attachment(
                order,
                makeAttachment(
                    key: key,
                    param: param,
                    description: description,
                    required: required
                )
            )
        }
        return .field(
            order,
            makeField(
                key: key,
                param: param,
                description: description,
                required: required
            )
        )
    }

    /// Builds a public form field.
    private static func makeField(
        key: String,
        param: [String: JSONValue],
        description: String,
        required: Bool
    ) -> VenueFormField {
        let type = param["type"]?.stringValue ?? ""
        let input = param["input"]?.stringValue ?? ""
        let choices = choices(from: param)
        let maxLength = param["maxLength"]?.intValue
        let label = param["fieldName"]?.stringValue ?? humanLabel(key)
        let defaultValue = param["default"]?.scalarString
        return VenueFormField(
            id: key,
            label: label,
            helpText: description.isEmpty ? nil : description,
            kind: fieldKind(
                type: type,
                input: input,
                choices: choices,
                maxLength: maxLength
            ),
            isRequired: required,
            defaultValue: defaultValue,
            choices: choices,
            maxLength: maxLength
        )
    }

    /// Builds an attachment requirement.
    private static func makeAttachment(
        key: String,
        param: [String: JSONValue],
        description: String,
        required: Bool
    ) -> AttachmentRequirement {
        let extensions = param["extensions"]?.arrayValue?.compactMap(\.stringValue)
            ?? (key.lowercased().contains("pdf") ? ["pdf"] : [])
        let maxSize = param["maxSize"]?.doubleValue ?? 20
        let maxCount = param["maxCount"]?.intValue
            ?? param["maxFiles"]?.intValue
            ?? param["maxFileCount"]?.intValue
            ?? 1
        return AttachmentRequirement(
            id: key,
            label: humanLabel(key),
            isRequired: required,
            allowedExtensions: extensions.map { $0.lowercased() },
            maxBytesPerFile: Int(maxSize * 1024 * 1024),
            maxFileCount: maxCount,
            helpText: description.isEmpty ? nil : description
        )
    }

    /// Resolves the public field kind.
    private static func fieldKind(
        type: String,
        input: String,
        choices: [String],
        maxLength: Int?
    ) -> FieldKind {
        if type.hasPrefix("profile") || type.hasPrefix("author") {
            return .authors
        }
        if type.contains("[]") {
            return .multipleChoice
        }
        if input == "textarea" {
            return .longText
        }
        if input == "checkbox" {
            return .consent
        }
        if input == "radio" || input == "select" {
            return .singleChoice
        }
        if !choices.isEmpty {
            return .singleChoice
        }
        if let maxLength, maxLength > 500 {
            return .longText
        }
        return .singleLine
    }

    /// Extracts enum choices.
    private static func choices(from param: [String: JSONValue]) -> [String] {
        guard let values = param["enum"]?.arrayValue else {
            return []
        }
        return values.compactMap { item in
            if let string = item.stringValue {
                return string
            }
            if let object = item.objectValue {
                return object["value"]?.scalarString ?? object["description"]?.stringValue
            }
            return item.scalarString
        }
    }

    /// Converts a field key into a display label.
    private static func humanLabel(_ key: String) -> String {
        let spaced = key.replacingOccurrences(of: "_", with: " ")
        switch spaced.lowercased() {
        case "pdf":
            return "PDF"
        case "authorids":
            return "Authors"
        case "tldr":
            return "TL;DR"
        default:
            guard let first = spaced.first else {
                return spaced
            }
            return String(first).uppercased() + spaced.dropFirst()
        }
    }
}
