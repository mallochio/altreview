import SwiftUI

/// Selectable topic filter chip with a selected accessibility trait.
public struct TopicChip: View {
    /// Chip label.
    public let title: String
    /// Whether the chip is selected.
    public let isSelected: Bool
    /// Action invoked when tapped.
    public let action: () -> Void
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The chip button.
    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(theme.typography.font(for: .chip))
                .tracking(theme.typography.tracking(for: .chip))
                .textCase(theme == .nocturne ? .uppercase : nil)
                .foregroundStyle(isSelected ? theme.palette.selectedControlForeground : theme.palette.chipForeground)
                .padding(.horizontal, 16)
                .frame(minHeight: max(theme.layout.minTapTarget, 44))
                .background(isSelected ? theme.palette.selectedControlBackground : theme.palette.chipBackground, in: shape)
                .overlay(shape.stroke(isSelected ? Color.clear : theme.palette.line, lineWidth: 1))
        }
        .buttonStyle(ThemePressButtonStyle(
            scale: reduceMotion ? 1 : 0.96,
            animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
        ))
        .accessibilityLabel(title)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Capsule or rounded rectangle chip shape for the active theme.
    private var shape: AnyShape {
        if theme.layout.chipCornerRadius >= 999 {
            return AnyShape(Capsule())
        }
        return AnyShape(RoundedRectangle(cornerRadius: theme.layout.chipCornerRadius, style: .continuous))
    }
}
