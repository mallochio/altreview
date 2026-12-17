import SwiftUI

/// Renders a field label with required marker and help text.
struct AppFieldHeader: View {
    /// The field label.
    let label: String
    /// Whether the field is required.
    let isRequired: Bool
    /// Optional help text.
    var helpText: String?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the header.
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                Text(label)
                    .font(theme.typography.subheadline.weight(.semibold))
                    .foregroundStyle(theme.palette.textPrimary)
                if isRequired {
                    Text("Required")
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.palette.accentText)
                }
            }
            if let helpText {
                Text(helpText)
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Renders an inline field validation message.
struct AppFieldError: View {
    /// The validation message.
    let message: String
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the error text.
    var body: some View {
        Text(message)
            .font(theme.typography.caption)
            .foregroundStyle(theme.palette.danger)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(Text("Error: \(message)"))
    }
}

/// A themed single-line or authors text field.
struct AppTextField: View {
    /// The field label.
    let label: String
    /// Whether the field is required.
    let isRequired: Bool
    /// Optional help text.
    var helpText: String?
    /// The text binding.
    @Binding var text: String
    /// The validation message, if any.
    var errorMessage: String?
    /// The maximum character count, if any.
    var maxLength: Int?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the text field.
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AppFieldHeader(label: label, isRequired: isRequired, helpText: helpText)
            TextField(label, text: $text)
                .font(theme.typography.field)
                .foregroundStyle(theme.palette.textPrimary)
                .padding(.horizontal, 12)
                .frame(minHeight: theme.layout.fieldHeight)
                .background(
                    theme.palette.fieldBackground,
                    in: RoundedRectangle(cornerRadius: theme.layout.fieldCornerRadius, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: theme.layout.fieldCornerRadius, style: .continuous)
                        .stroke(errorMessage == nil ? theme.palette.line : theme.palette.danger, lineWidth: 1)
                }
                .accessibilityLabel(Text(label + (isRequired ? ", required" : "")))
                .onChange(of: text) { _, newValue in
                    if let maxLength, newValue.count > maxLength {
                        text = String(newValue.prefix(maxLength))
                    }
                }
            if let maxLength {
                Text("\(text.count)/\(maxLength)")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.textMuted)
                    .accessibilityLabel(Text("\(text.count) of \(maxLength) characters"))
            }
            if let errorMessage {
                AppFieldError(message: errorMessage)
            }
        }
    }
}

/// A themed multiline text editor field.
struct AppTextEditorField: View {
    /// The field label.
    let label: String
    /// Whether the field is required.
    let isRequired: Bool
    /// Optional help text.
    var helpText: String?
    /// The text binding.
    @Binding var text: String
    /// The validation message, if any.
    var errorMessage: String?
    /// The maximum character count, if any.
    var maxLength: Int?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the editor field.
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AppFieldHeader(label: label, isRequired: isRequired, helpText: helpText)
            TextEditor(text: $text)
                .font(theme.typography.field)
                .foregroundStyle(theme.palette.textPrimary)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 120)
                .padding(8)
                .background(
                    theme.palette.fieldBackground,
                    in: RoundedRectangle(cornerRadius: theme.layout.fieldCornerRadius, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: theme.layout.fieldCornerRadius, style: .continuous)
                        .stroke(errorMessage == nil ? theme.palette.line : theme.palette.danger, lineWidth: 1)
                }
                .accessibilityLabel(Text(label + (isRequired ? ", required" : "")))
                .onChange(of: text) { _, newValue in
                    if let maxLength, newValue.count > maxLength {
                        text = String(newValue.prefix(maxLength))
                    }
                }
            if let maxLength {
                Text("\(text.count)/\(maxLength)")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.textMuted)
                    .accessibilityLabel(Text("\(text.count) of \(maxLength) characters"))
            }
            if let errorMessage {
                AppFieldError(message: errorMessage)
            }
        }
    }
}

/// A themed single-choice picker field.
struct AppSingleChoiceField: View {
    /// The field label.
    let label: String
    /// Whether the field is required.
    let isRequired: Bool
    /// Optional help text.
    var helpText: String?
    /// The available choices.
    let choices: [String]
    /// The selected choice.
    @Binding var selection: String
    /// The validation message, if any.
    var errorMessage: String?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the picker field.
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AppFieldHeader(label: label, isRequired: isRequired, helpText: helpText)
            Picker(label, selection: $selection) {
                Text("Choose…").tag("")
                ForEach(choices, id: \.self) { choice in
                    Text(choice).tag(choice)
                }
            }
            .pickerStyle(.menu)
            .font(theme.typography.field)
            .foregroundStyle(theme.palette.textPrimary)
            .frame(maxWidth: .infinity, minHeight: theme.layout.fieldHeight, alignment: .leading)
            .padding(.horizontal, 8)
            .background(
                theme.palette.fieldBackground,
                in: RoundedRectangle(cornerRadius: theme.layout.fieldCornerRadius, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: theme.layout.fieldCornerRadius, style: .continuous)
                    .stroke(errorMessage == nil ? theme.palette.line : theme.palette.danger, lineWidth: 1)
            }
            .accessibilityLabel(Text(label + (isRequired ? ", required" : "")))
            if let errorMessage {
                AppFieldError(message: errorMessage)
            }
        }
    }
}
