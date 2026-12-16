import SwiftUI

/// Accessible picker for Margin, Nocturne, and Tempo.
public struct ThemePickerView: View {
    /// Currently selected theme binding.
    @Binding private var selection: Theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a picker bound to a theme selection.
    public init(selection: Binding<Theme>) {
        _selection = selection
    }

    /// The theme choice list.
    public var body: some View {
        VStack(spacing: 10) {
            ForEach(Theme.allCases) { theme in
                ThemePickerRow(theme: theme, isSelected: selection == theme) {
                    select(theme)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    /// Selects a theme with a crossfade that respects Reduce Motion.
    private func select(_ theme: Theme) {
        guard selection != theme else { return }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            selection = theme
        }
    }
}
