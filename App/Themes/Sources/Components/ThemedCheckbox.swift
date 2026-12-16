import SwiftUI

/// Accessible themed checkbox with a 44pt hit target.
public struct ThemedCheckbox: View {
    /// Accessible label describing the toggle action.
    public let label: String
    /// Whether the checkbox is checked.
    public let isOn: Bool
    /// Action invoked on tap.
    public let action: () -> Void
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The checkbox button.
    public var body: some View {
        Button(action: action) {
            box
                .frame(width: 44, height: 44)
        }
        .buttonStyle(ThemePressButtonStyle(
            scale: reduceMotion ? 1 : theme.motion.iconButtonPressScale,
            animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
        ))
        .accessibilityLabel(label)
        .accessibilityValue(isOn ? "Checked" : "Unchecked")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Themed checkbox glyph.
    private var box: some View {
        ZStack {
            shape
                .fill(isOn ? theme.palette.accent : Color.clear)
            shape
                .stroke(isOn ? theme.palette.accent : theme.palette.checkLine, lineWidth: ringWidth)
            if isOn {
                Image(systemName: "checkmark")
                    .font(.system(size: glyphSize, weight: .bold))
                    .foregroundStyle(theme.palette.accentForeground)
            }
        }
        .frame(width: boxSize, height: boxSize)
    }

    /// Circle for Margin and Tempo, rounded square for Nocturne.
    private var shape: AnyShape {
        switch theme {
        case .margin, .tempo:
            AnyShape(Circle())
        case .nocturne:
            AnyShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    /// Checkbox side length in points.
    private var boxSize: CGFloat {
        switch theme {
        case .margin, .nocturne: 22
        case .tempo: 26
        }
    }

    /// Checkbox ring width in points.
    private var ringWidth: CGFloat {
        switch theme {
        case .margin, .nocturne: 1.6
        case .tempo: 1.8
        }
    }

    /// Checkmark size in points.
    private var glyphSize: CGFloat {
        theme == .tempo ? 13 : 12
    }
}
