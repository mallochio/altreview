import SwiftUI

/// Visual style for themed buttons.
enum AppButtonStyle: Sendable {
    /// Filled primary action.
    case primary
    /// Outlined secondary action.
    case secondary
    /// Destructive action.
    case destructive
}

/// The label content shared by themed buttons and navigation links.
struct AppButtonLabel: View {
    /// The button title.
    let title: String
    /// An optional leading symbol.
    var systemImage: String?
    /// The visual style.
    var style: AppButtonStyle = .primary
    /// Whether to show a progress indicator.
    var isLoading = false
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The foreground color for the style.
    private var foreground: Color {
        switch style {
        case .primary: theme.palette.primaryButtonForeground
        case .secondary: theme.palette.textPrimary
        case .destructive: theme.palette.danger
        }
    }

    /// The background color for the style.
    private var background: Color {
        switch style {
        case .primary: theme.palette.primaryButtonBackground
        case .secondary: theme.palette.surface
        case .destructive: theme.palette.danger.opacity(0.12)
        }
    }

    /// The corner radius for the style.
    private var cornerRadius: CGFloat {
        theme.layout.buttonIsCapsule
            ? theme.layout.primaryButtonHeight / 2
            : theme.layout.controlCornerRadius
    }

    /// Renders the styled label content.
    var body: some View {
        HStack(spacing: 8) {
            if isLoading {
                ProgressView()
                    .tint(foreground)
                    .accessibilityHidden(true)
            } else if let systemImage {
                Image(systemName: systemImage)
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(theme.typography.button)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(foreground)
        .frame(maxWidth: .infinity, minHeight: theme.layout.primaryButtonHeight)
        .padding(.horizontal, 16)
        .background(background, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay {
            if style == .secondary {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(theme.palette.line, lineWidth: 1)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

/// A themed button with press feedback and disabled state.
struct AppButton: View {
    /// The button title.
    let title: String
    /// An optional leading symbol.
    var systemImage: String?
    /// The visual style.
    var style: AppButtonStyle = .primary
    /// Whether a task is running.
    var isLoading = false
    /// Whether the button is enabled.
    var isEnabled = true
    /// The action performed on tap.
    let action: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Renders the button.
    var body: some View {
        Button(action: action) {
            AppButtonLabel(
                title: title,
                systemImage: systemImage,
                style: style,
                isLoading: isLoading
            )
        }
        .buttonStyle(
            ThemePressButtonStyle(
                scale: theme.motion.primaryPressScale,
                animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
            )
        )
        .disabled(!isEnabled || isLoading)
        .opacity(isEnabled ? 1 : 0.5)
        .accessibilityLabel(Text(title))
        .accessibilityValue(isLoading ? Text("Working") : Text(""))
    }
}

/// A circular or rounded icon-only button meeting the minimum tap target.
struct AppIconButton: View {
    /// The SF Symbol name.
    let systemImage: String
    /// The VoiceOver label.
    let accessibilityLabel: String
    /// Whether the icon is in an active state.
    var isActive = false
    /// Whether the button is enabled.
    var isEnabled = true
    /// The action performed on tap.
    let action: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The corner radius for the icon background.
    private var cornerRadius: CGFloat {
        switch theme.layout.iconButtonShape {
        case .circle:
            theme.layout.minTapTarget / 2
        case let .roundedRectangle(radius):
            radius
        }
    }

    /// The background color for the current state.
    private var background: Color {
        isActive ? theme.palette.selectedControlBackground : theme.palette.surface
    }

    /// The foreground color for the current state.
    private var foreground: Color {
        isActive ? theme.palette.selectedControlForeground : theme.palette.textPrimary
    }

    /// Renders the icon button.
    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(theme.typography.body.weight(.semibold))
                .foregroundStyle(foreground)
                .frame(
                    width: theme.layout.minTapTarget,
                    height: theme.layout.minTapTarget
                )
                .background(
                    background,
                    in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(theme.palette.line, lineWidth: 1)
                }
        }
        .buttonStyle(
            ThemePressButtonStyle(
                scale: theme.motion.iconButtonPressScale,
                animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
            )
        )
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
        .accessibilityLabel(Text(accessibilityLabel))
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
