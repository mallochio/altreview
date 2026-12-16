import SwiftUI

/// Full-width themed button with loading, disabled, and press states.
public struct ThemedButton: View {
    /// Button title.
    public let title: String
    /// Optional SF Symbol shown with the title.
    public let systemImage: String?
    /// Visual role of the button.
    public let style: ThemedButtonStyle
    /// Whether the button shows a loading indicator.
    public let isLoading: Bool
    /// Whether the button accepts taps.
    public let isEnabled: Bool
    /// Action invoked on tap.
    public let action: () -> Void
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The themed button.
    public var body: some View {
        Button(action: action) {
            labelContent
                .font(theme.typography.font(for: .button))
                .tracking(theme.typography.tracking(for: .button))
                .foregroundStyle(foreground)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, minHeight: max(theme.layout.primaryButtonHeight, theme.layout.minTapTarget))
                .background(background, in: shape)
                .overlay(shape.stroke(borderColor, lineWidth: borderWidth))
                .shadow(color: shadowColor, radius: style == .primary ? 14 : 0, y: style == .primary ? 8 : 0)
        }
        .buttonStyle(ThemePressButtonStyle(
            scale: reduceMotion ? 1 : theme.motion.primaryPressScale,
            animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
        ))
        .disabled(!isEnabled || isLoading)
        .opacity(isEnabled ? 1 : 0.45)
        .accessibilityLabel(isLoading ? "\(title), loading" : title)
    }

    /// Button label arrangement for each theme and style.
    @ViewBuilder
    private var labelContent: some View {
        if isLoading {
            HStack(spacing: 8) {
                ProgressView().tint(foreground)
                Text(title)
            }
        } else if theme == .nocturne, style == .primary {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage).accessibilityHidden(true)
                }
                Text(title)
                Spacer(minLength: 8)
                Image(systemName: "arrow.right").accessibilityHidden(true)
            }
        } else {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage).accessibilityHidden(true)
                }
                Text(title)
            }
        }
    }

    /// Capsule or rounded rectangle button shape for the active theme.
    private var shape: AnyShape {
        if theme.layout.buttonIsCapsule {
            return AnyShape(Capsule())
        }
        return AnyShape(RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous))
    }

    /// Button fill for the selected role.
    private var background: Color {
        switch style {
        case .primary: theme.palette.primaryButtonBackground
        case .save: theme.palette.saveButtonBackground
        case .secondary, .destructive: theme.palette.surface
        }
    }

    /// Button foreground for the selected role.
    private var foreground: Color {
        switch style {
        case .primary: theme.palette.primaryButtonForeground
        case .save: theme.palette.saveButtonForeground
        case .secondary: theme.palette.textPrimary
        case .destructive: theme.palette.danger
        }
    }

    /// Button border for outlined roles.
    private var borderColor: Color {
        switch style {
        case .primary, .save: .clear
        case .secondary: theme.palette.line
        case .destructive: theme.palette.danger.opacity(0.45)
        }
    }

    /// Button border width for outlined roles.
    private var borderWidth: CGFloat {
        style == .primary || style == .save ? 0 : 1
    }

    /// Shadow tint for primary buttons.
    private var shadowColor: Color {
        theme.palette.primaryButtonBackground.opacity(0.3)
    }
}
