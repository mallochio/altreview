import SwiftUI

/// 44pt themed icon button used for bookmark, bell, calendar, and toolbar actions.
public struct ThemedIconButton: View {
    /// Accessible label for the action.
    public let label: String
    /// SF Symbol name.
    public let systemImage: String
    /// Whether the control is in an active or selected state.
    public let isActive: Bool
    /// Action invoked on tap.
    public let action: () -> Void
    /// Whether the active state uses the theme's filled emphasis.
    private let fillsWhenActive: Bool
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a themed icon button.
    public init(
        label: String,
        systemImage: String,
        isActive: Bool,
        fillsWhenActive: Bool = false,
        action: @escaping () -> Void
    ) {
        self.label = label
        self.systemImage = systemImage
        self.isActive = isActive
        self.fillsWhenActive = fillsWhenActive
        self.action = action
    }

    /// The icon button.
    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: 44, height: 44)
                .background(background, in: shape)
                .overlay(shape.stroke(border, lineWidth: borderWidth))
        }
        .buttonStyle(ThemePressButtonStyle(
            scale: reduceMotion ? 1 : theme.motion.iconButtonPressScale,
            animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
        ))
        .accessibilityLabel(label)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    /// Circle or rounded rectangle shape for the active theme.
    private var shape: AnyShape {
        switch theme.layout.iconButtonShape {
        case .circle:
            AnyShape(Circle())
        case let .roundedRectangle(radius):
            AnyShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        }
    }

    /// Icon foreground for active and resting states.
    private var foreground: Color {
        switch theme {
        case .margin: return isActive ? theme.palette.accentText : theme.palette.textPrimary
        case .nocturne:
            if isActive, fillsWhenActive { return theme.palette.accentForeground }
            return isActive ? theme.palette.accent : theme.palette.textPrimary
        case .tempo:
            if isActive, fillsWhenActive { return theme.palette.highlight }
            return theme.palette.textPrimary
        }
    }

    /// Icon button fill for active and resting states.
    private var background: Color {
        switch theme {
        case .margin: return theme.palette.surface.opacity(isActive ? 1 : 0.78)
        case .nocturne:
            if isActive, fillsWhenActive { return theme.palette.accent }
            return isActive ? theme.palette.accentSoft : theme.palette.surface
        case .tempo:
            if isActive, fillsWhenActive { return theme.palette.textPrimary }
            return isActive ? theme.palette.highlight : theme.palette.surface
        }
    }

    /// Icon button border for active and resting states.
    private var border: Color {
        switch theme {
        case .margin: theme.palette.line
        case .nocturne: isActive ? theme.palette.accent.opacity(fillsWhenActive ? 1 : 0.4) : theme.palette.line
        case .tempo: theme.palette.textPrimary
        }
    }

    /// Border width for the active theme.
    private var borderWidth: CGFloat {
        theme == .tempo ? 1.5 : 1
    }
}
