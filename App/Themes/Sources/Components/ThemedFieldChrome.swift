import SwiftUI

/// Shared label, help text, and error chrome for themed form fields.
struct ThemedFieldChrome<Content: View>: View {
    /// Field label.
    let title: String
    /// Optional help text shown below the field.
    let helpText: String?
    /// Optional validation error shown below the field.
    let errorText: String?
    /// Field control content.
    private let content: Content
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates field chrome around a form control.
    init(
        title: String,
        helpText: String?,
        errorText: String?,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.helpText = helpText
        self.errorText = errorText
        self.content = content()
    }

    /// The label, control, and supporting text.
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !title.isEmpty {
                Text(title)
                    .font(theme.typography.font(for: .caption))
                    .tracking(theme.typography.tracking(for: .caption))
                    .foregroundStyle(theme.palette.textPrimary)
            }
            content
            supportingText
        }
        .onChange(of: errorText) { _, newValue in
            guard let newValue, !newValue.isEmpty else { return }
            AccessibilityNotification.Announcement("Error: \(newValue)").post()
        }
    }

    /// Error or help text below the control.
    @ViewBuilder
    private var supportingText: some View {
        if let errorText {
            Text(errorText)
                .font(theme.typography.font(for: .footnote))
                .foregroundStyle(theme.palette.danger)
                .accessibilityLabel("Error: \(errorText)")
        } else if let helpText {
            Text(helpText)
                .font(theme.typography.font(for: .footnote))
                .foregroundStyle(theme.palette.textMuted)
        }
    }
}
