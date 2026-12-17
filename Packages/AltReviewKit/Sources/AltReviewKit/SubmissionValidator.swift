import Foundation

/// Validates venue form values before preparing a submission.
enum SubmissionValidator {
    /// Validates a draft and returns the preview fields in form order.
    static func validate(draft: SubmissionDraft, form: VenueForm) throws -> [PreviewField] {
        guard draft.venueID == form.venueID else {
            throw AltReviewError.invalidInput("Draft venue does not match the form.")
        }
        let knownIDs = Set(form.fields.map(\.id))
        for key in draft.values.keys where !knownIDs.contains(key) {
            throw AltReviewError.invalidInput("Unknown field: \(key).")
        }
        var fields: [PreviewField] = []
        for field in form.fields {
            let value = draft.values[field.id]
            try validate(value: value, for: field)
            fields.append(PreviewField(label: field.label, value: value?.displayText ?? ""))
        }
        return fields
    }

    /// Validates one field value.
    private static func validate(value: FieldValue?, for field: VenueFormField) throws {
        switch field.kind {
        case .singleLine, .longText:
            try validateText(value: value, for: field)
        case .singleChoice:
            try validateSingleChoice(value: value, for: field)
        case .multipleChoice:
            try validateMultipleChoice(value: value, for: field)
        case .authors:
            try validateAuthors(value: value, for: field)
        case .consent:
            try validateConsent(value: value, for: field)
        }
    }

    /// Validates a text field.
    private static func validateText(value: FieldValue?, for field: VenueFormField) throws {
        let text: String
        switch value {
        case let .text(string):
            text = string
        case nil:
            text = ""
        default:
            throw AltReviewError.invalidInput("\(field.label) expects text.")
        }
        if field.isRequired && isBlank(text) {
            throw AltReviewError.invalidInput("\(field.label) is required.")
        }
        if let maxLength = field.maxLength, text.count > maxLength {
            throw AltReviewError.invalidInput("\(field.label) must be at most \(maxLength) characters.")
        }
    }

    /// Validates a single-choice field.
    private static func validateSingleChoice(value: FieldValue?, for field: VenueFormField) throws {
        let choice: String
        switch value {
        case let .text(string):
            choice = string
        case let .choices(values):
            guard values.count == 1 else {
                throw AltReviewError.invalidInput("\(field.label) accepts one choice.")
            }
            choice = values[0]
        case nil:
            choice = ""
        default:
            throw AltReviewError.invalidInput("\(field.label) expects a choice.")
        }
        if field.isRequired, isBlank(choice) {
            throw AltReviewError.invalidInput("\(field.label) is required.")
        }
        if !isBlank(choice), !field.choices.isEmpty, !field.choices.contains(choice) {
            throw AltReviewError.invalidInput("Choose a valid option for \(field.label).")
        }
    }

    /// Validates a multiple-choice field.
    private static func validateMultipleChoice(value: FieldValue?, for field: VenueFormField) throws {
        let choices: [String]
        switch value {
        case let .choices(values):
            choices = values
        case nil:
            choices = []
        default:
            throw AltReviewError.invalidInput("\(field.label) expects choices.")
        }
        if field.isRequired, choices.isEmpty {
            throw AltReviewError.invalidInput("\(field.label) is required.")
        }
        if choices.contains(where: isBlank) {
            throw AltReviewError.invalidInput("\(field.label) contains an empty choice.")
        }
        for choice in choices where !field.choices.isEmpty && !field.choices.contains(choice) {
            throw AltReviewError.invalidInput("Choose valid options for \(field.label).")
        }
    }

    /// Validates an author list field.
    private static func validateAuthors(value: FieldValue?, for field: VenueFormField) throws {
        let authors: [String]
        switch value {
        case let .authors(values):
            authors = values
        case nil:
            authors = []
        default:
            throw AltReviewError.invalidInput("\(field.label) expects author names.")
        }
        if field.isRequired, authors.isEmpty {
            throw AltReviewError.invalidInput("\(field.label) is required.")
        }
        if authors.contains(where: isBlank) {
            throw AltReviewError.invalidInput("\(field.label) contains an empty author.")
        }
    }

    /// Validates a consent field.
    private static func validateConsent(value: FieldValue?, for field: VenueFormField) throws {
        guard let value else {
            if field.isRequired {
                throw AltReviewError.invalidInput("\(field.label) is required.")
            }
            return
        }
        guard case let .consent(flag) = value else {
            throw AltReviewError.invalidInput("\(field.label) expects consent.")
        }
        if field.isRequired, !flag {
            throw AltReviewError.invalidInput("\(field.label) is required.")
        }
    }

    /// Returns whether text contains only whitespace.
    private static func isBlank(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
