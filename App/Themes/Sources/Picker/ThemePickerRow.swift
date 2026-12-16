import SwiftUI

/// One accessible row in the theme picker.
struct ThemePickerRow: View {
    /// Theme represented by the row.
    let theme: Theme
    /// Whether this row is currently selected.
    let isSelected: Bool
    /// Action invoked when the row is chosen.
    let onSelect: () -> Void
    /// Active app theme used for row chrome.
    @Environment(\.theme) private var appTheme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The selectable row.
    var body: some View {
        Button(action: onSelect) {
            rowContent
        }
        .buttonStyle(ThemePressButtonStyle(
            scale: reduceMotion ? 1 : 0.985,
            animation: appTheme.motion.pressAnimation(reduceMotion: reduceMotion)
        ))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(theme.displayName) theme")
        .accessibilityValue(isSelected ? "\(theme.tagline), selected" : theme.tagline)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Swatch, names, and selection mark.
    private var rowContent: some View {
        HStack(spacing: 12) {
            ThemePalettePreview(theme: theme)
            VStack(alignment: .leading, spacing: 3) {
                Text(theme.displayName)
                    .font(appTheme.typography.font(for: .cardTitle))
                    .tracking(appTheme.typography.tracking(for: .cardTitle))
                    .foregroundStyle(appTheme.palette.textPrimary)
                Text(theme.tagline)
                    .font(appTheme.typography.font(for: .footnote))
                    .foregroundStyle(appTheme.palette.textMuted)
            }
            Spacer(minLength: 8)
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(isSelected ? appTheme.palette.accent : appTheme.palette.checkLine)
                .accessibilityHidden(true)
        }
        .padding(12)
        .frame(minHeight: appTheme.layout.minTapTarget)
        .background(appTheme.palette.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(isSelected ? appTheme.palette.accent : appTheme.palette.line, lineWidth: isSelected ? 2 : 1)
        )
    }
}
