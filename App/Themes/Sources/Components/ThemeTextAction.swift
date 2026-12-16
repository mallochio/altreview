import SwiftUI

/// Compact text action with a 44pt touch target.
struct ThemeTextAction: View {
    /// Action title.
    let title: String
    /// Text color.
    let foreground: Color
    /// Action invoked on tap.
    let action: () -> Void
    /// Active theme from the environment.
    @Environment(\.theme) var theme

    /// The text button.
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(theme.typography.font(for: .button))
                .tracking(theme.typography.tracking(for: .button))
                .foregroundStyle(foreground)
                .underline()
                .padding(.horizontal, 4)
                .frame(minWidth: 44, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}
