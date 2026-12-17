import SwiftUI

/// Compact accessible theme menu for toolbars and headers.
public struct ThemeMenuPicker: View {
    /// Currently selected theme binding.
    @Binding private var selection: Theme

    /// Creates a menu picker bound to a theme selection.
    public init(selection: Binding<Theme>) {
        _selection = selection
    }

    /// The menu picker content.
    public var body: some View {
        Menu {
            Picker("Theme", selection: $selection) {
                ForEach(Theme.allCases) { theme in
                    Text(theme.displayName).tag(theme)
                }
            }
        } label: {
            Label("Theme", systemImage: "paintpalette")
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
        }
        .accessibilityLabel("Theme")
        .accessibilityValue(selection.displayName)
    }
}
