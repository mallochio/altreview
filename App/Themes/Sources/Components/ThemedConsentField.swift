import SwiftUI

/// Consent checkbox field for submission and confirmation forms.
public struct ThemedConsentField: View {
    /// Consent statement label.
    private let title: String
    /// Whether consent is given.
    @Binding private var isOn: Bool
    /// Optional help text.
    private let helpText: String?
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates a consent field.
    public init(title: String, isOn: Binding<Bool>, helpText: String? = nil) {
        self.title = title
        _isOn = isOn
        self.helpText = helpText
    }

    /// The checkbox and supporting help text.
    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ThemedCheckbox(label: title, isOn: isOn) {
                isOn.toggle()
            }
            if let helpText {
                Text(helpText)
                    .font(theme.typography.font(for: .footnote))
                    .foregroundStyle(theme.palette.textMuted)
                    .padding(.leading, 4)
            }
        }
    }
}
