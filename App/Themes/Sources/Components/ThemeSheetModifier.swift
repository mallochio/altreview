import SwiftUI

/// Applies theme corner radius, drag indicator, and background to a sheet.
private struct ThemedSheetModifier: ViewModifier {
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates a themed sheet modifier.
    init() {}

    /// Applies the sheet presentation styling.
    func body(content: Content) -> some View {
        content
            .presentationCornerRadius(theme.layout.sheetCornerRadius)
            .presentationDragIndicator(.visible)
            .presentationBackground(theme.palette.sheetBackground)
    }
}

public extension View {
    /// Applies the active theme's sheet radius, grabber, and background.
    func themedSheet() -> some View {
        modifier(ThemedSheetModifier())
    }
}
