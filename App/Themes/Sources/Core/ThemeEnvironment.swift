import SwiftUI

/// Environment key carrying the active altreview theme.
private struct ThemeEnvironmentKey: EnvironmentKey {
    /// Default theme when no root theme has been injected.
    static let defaultValue: Theme = .margin
}

public extension EnvironmentValues {
    // swiftformat:disable environmentEntry - reason: lint policy requires doc comments and iOS 17 deployment target cannot use the iOS 18 @Entry macro
    /// Active altreview theme for the current view hierarchy.
    var theme: Theme {
        get { self[ThemeEnvironmentKey.self] }
        set { self[ThemeEnvironmentKey.self] = newValue }
    }
    // swiftformat:enable environmentEntry
}

/// Applies the active theme, appearance, tint, and background to a view.
private struct ThemeModifier: ViewModifier {
    /// Theme applied by the modifier.
    let theme: Theme

    /// Creates a theme modifier.
    init(theme: Theme) {
        self.theme = theme
    }

    /// Applies the theme to the modified view.
    func body(content: Content) -> some View {
        content
            .environment(\.theme, theme)
            .preferredColorScheme(theme.colorScheme)
            .tint(theme.palette.accent)
            .background(ThemeBackgroundView(theme: theme))
    }
}

/// Applies the background canvas for the active theme.
private struct ThemeBackgroundModifier: ViewModifier {
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates a theme background modifier.
    init() {}

    /// Applies the background canvas behind the modified view.
    func body(content: Content) -> some View {
        content.background(ThemeBackgroundView(theme: theme))
    }
}

public extension View {
    /// Injects a theme, registers fonts, and applies appearance and background.
    @MainActor
    func theme(_ theme: Theme) -> some View {
        ThemeFontRegistrar.registerIfNeeded()
        return modifier(ThemeModifier(theme: theme))
    }

    /// Adds the active theme's canvas and ambient background.
    func themeBackground() -> some View {
        modifier(ThemeBackgroundModifier())
    }
}
