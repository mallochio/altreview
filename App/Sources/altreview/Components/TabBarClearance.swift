import SwiftUI

/// Reserves the themed tab bar's height below scrollable content.
private struct TabBarClearanceModifier: ViewModifier {
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Adds the tab bar height as a bottom safe-area inset.
    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: theme.layout.tabBarHeight)
        }
    }
}

extension View {
    /// Keeps scrollable content clear of the themed tab bar overlay.
    func tabBarClearance() -> some View {
        modifier(TabBarClearanceModifier())
    }
}
