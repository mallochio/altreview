import SwiftUI

/// Semantic style of a themed toast.
public enum ToastStyle: Sendable {
    /// Neutral informational toast.
    case info
    /// Success confirmation toast.
    case success
    /// Error toast.
    case error
}

/// Themed toast banner shown above the tab bar.
public struct ToastView: View {
    /// Toast message.
    public let message: String
    /// Semantic toast style.
    public let style: ToastStyle
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// The toast banner.
    public var body: some View {
        HStack(spacing: 8) {
            Image(systemName: iconName)
                .font(.system(size: 13, weight: .bold))
                .accessibilityHidden(true)
            Text(message)
                .font(theme.typography.font(for: .caption))
                .tracking(theme.typography.tracking(for: .caption))
                .lineLimit(2)
        }
        .foregroundStyle(foreground)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(background, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: theme.layout.floatingShadowColor, radius: theme.layout.floatingShadowRadius, y: theme.layout.floatingShadowY)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(message)
        .accessibilityAddTraits(.isStaticText)
    }

    /// SF Symbol shown beside the message.
    private var iconName: String {
        switch style {
        case .info: "info.circle.fill"
        case .success: "checkmark.circle.fill"
        case .error: "exclamationmark.triangle.fill"
        }
    }

    /// Toast background for the style.
    private var background: Color {
        switch style {
        case .info: theme.palette.toastBackground
        case .success: theme.palette.success
        case .error: theme.palette.danger
        }
    }

    /// Toast foreground for the style.
    private var foreground: Color {
        switch style {
        case .info: theme.palette.toastForeground
        case .success, .error: theme == .nocturne ? theme.palette.accentForeground : theme.palette.surface
        }
    }
}
