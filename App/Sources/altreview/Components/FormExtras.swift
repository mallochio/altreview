import SwiftUI

/// A themed multiple-choice checkbox group field.
struct AppMultiChoiceField: View {
    /// The field label.
    let label: String
    /// Whether the field is required.
    let isRequired: Bool
    /// Optional help text.
    var helpText: String?
    /// The available choices.
    let choices: [String]
    /// The selected choices.
    @Binding var selection: Set<String>
    /// The validation message, if any.
    var errorMessage: String?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the checkbox group.
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AppFieldHeader(label: label, isRequired: isRequired, helpText: helpText)
            VStack(alignment: .leading, spacing: 2) {
                ForEach(choices, id: \.self) { choice in
                    AppCheckbox(
                        isChecked: selection.contains(choice),
                        accessibilityLabel: choice
                    ) {
                        toggle(choice)
                    }
                }
            }
            if let errorMessage {
                AppFieldError(message: errorMessage)
            }
        }
    }

    /// Toggles a choice in the selection set.
    private func toggle(_ choice: String) {
        var updated = selection
        if updated.contains(choice) {
            updated.remove(choice)
        } else {
            updated.insert(choice)
        }
        selection = updated
    }
}

/// A themed consent checkbox field.
struct AppConsentField: View {
    /// The consent label.
    let label: String
    /// Whether consent is required.
    let isRequired: Bool
    /// The consent binding.
    @Binding var isOn: Bool
    /// The validation message, if any.
    var errorMessage: String?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the consent toggle.
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: $isOn) {
                Text(label)
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.palette.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .tint(theme.palette.accent)
            .frame(minHeight: theme.layout.minTapTarget)
            .accessibilityLabel(Text(label + (isRequired ? ", required" : "")))
            if let errorMessage {
                AppFieldError(message: errorMessage)
            }
        }
    }
}

/// A row describing one attached file with an optional remove action.
struct AttachmentRowView: View {
    /// The file name.
    let name: String
    /// The size and type detail.
    let detail: String
    /// Removes the attachment when provided.
    var onRemove: (() -> Void)?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the attachment row.
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "doc.fill")
                .foregroundStyle(theme.palette.accentText)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.palette.textPrimary)
                    .lineLimit(2)
                Text(detail)
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.textMuted)
            }
            Spacer(minLength: 0)
            if let onRemove {
                AppIconButton(
                    systemImage: "trash",
                    accessibilityLabel: "Remove \(name)",
                    action: onRemove
                )
            }
        }
        .padding(10)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: 1)
        }
    }
}

/// A sheet header with title and cancel button.
struct SheetHeaderView: View {
    /// The sheet title.
    let title: String
    /// Dismisses the sheet.
    let onCancel: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the header.
    var body: some View {
        HStack {
            Text(title)
                .font(theme.typography.sheetTitle)
                .foregroundStyle(theme.palette.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button(action: onCancel) {
                Text("Cancel")
                    .font(theme.typography.body.weight(.semibold))
                    .foregroundStyle(theme.palette.accentText)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Cancel"))
        }
        .padding(.horizontal, theme.layout.contentInset)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

/// A themed error banner with an icon.
struct ErrorBannerView: View {
    /// The error message.
    let message: String
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the banner.
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(theme.palette.danger)
                .accessibilityHidden(true)
            Text(message)
                .font(theme.typography.footnote)
                .foregroundStyle(theme.palette.danger)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.danger.opacity(0.1), in: RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("Error: \(message)"))
    }
}
