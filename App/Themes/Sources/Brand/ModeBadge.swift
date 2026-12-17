import SwiftUI

/// Explicit sample or live mode badge shown on primary screens.
public struct ModeBadge: View {
    /// Visible mode label such as "Sample mode · synthetic data".
    public let text: String
    /// Whether the badge represents sample mode.
    public let isSample: Bool
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates a mode badge with its label and mode kind.
    public init(text: String, isSample: Bool) {
        self.text = text
        self.isSample = isSample
    }

    /// The themed mode badge.
    public var body: some View {
        HStack(spacing: 6) {
            Image(systemName: isSample ? "shippingbox.fill" : "antenna.radiowaves.left.and.right")
                .font(.system(size: 10, weight: .bold))
                .accessibilityHidden(true)
            Text(text)
                .font(theme.typography.font(for: .statusPill))
                .tracking(theme.typography.tracking(for: .statusPill))
                .lineLimit(1)
        }
        .foregroundStyle(foreground)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(background, in: Capsule())
        .overlay(Capsule().stroke(border, lineWidth: 1))
        .frame(minHeight: 28)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }

    /// Foreground color for sample or live mode.
    private var foreground: Color {
        isSample ? theme.palette.accentText : theme.palette.danger
    }

    /// Background tint for sample or live mode.
    private var background: Color {
        isSample ? theme.palette.accentSoft : theme.palette.surface
    }

    /// Border tint for sample or live mode.
    private var border: Color {
        isSample ? theme.palette.accent.opacity(0.3) : theme.palette.danger.opacity(0.4)
    }
}
