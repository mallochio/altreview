import AltReviewKit
import SwiftUI

/// Adapts a venue-defined field to its corresponding native control.
struct SubmissionField: View {
    /// The venue's definition.
    let field: VenueFormField
    /// The current form value.
    @Binding var value: FieldValue?

    /// The label rendered as untrusted plain text.
    private var label: String { SafeContent.plainText(field.label) }

    /// Optional plain-text instructions.
    private var help: String? { field.helpText.map { SafeContent.plainText($0) } }

    /// The field's native control.
    var body: some View {
        switch field.kind {
        case .singleLine:
            AppTextField(label: label, isRequired: field.isRequired, helpText: help, text: text, maxLength: field.maxLength)
        case .longText:
            AppTextEditorField(label: label, isRequired: field.isRequired, helpText: help, text: text, maxLength: field.maxLength)
        case .singleChoice:
            AppSingleChoiceField(label: label, isRequired: field.isRequired, helpText: help, choices: field.choices, selection: text)
        case .multipleChoice:
            AppMultiChoiceField(label: label, isRequired: field.isRequired, helpText: help, choices: field.choices, selection: choices)
        case .authors:
            VStack(alignment: .leading) {
                AppFieldHeader(label: label, isRequired: field.isRequired, helpText: help)
                ThemedAuthorsField(title: label, authors: authors)
            }
        case .consent:
            AppConsentField(label: label, isRequired: field.isRequired, isOn: consent)
        }
    }

    /// Connects a single text value to the draft.
    private var text: Binding<String> {
        Binding(get: { value?.displayText ?? "" }, set: { value = $0.isEmpty ? nil : .text($0) })
    }

    /// Connects multi-selection in the displayed order to the draft.
    private var choices: Binding<Set<String>> {
        Binding(get: {
            if case let .choices(selected) = value { return Set(selected) }
            return []
        }, set: { selected in
            value = .choices(field.choices.filter(selected.contains))
        })
    }

    /// Connects author entries to the draft without blank placeholder rows.
    private var authors: Binding<[String]> {
        Binding(get: {
            if case let .authors(names) = value { return names }
            return []
        }, set: { value = .authors($0) })
    }

    /// Connects consent to the draft.
    private var consent: Binding<Bool> {
        Binding(get: { value == .consent(true) }, set: { value = .consent($0) })
    }
}
