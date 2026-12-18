import SwiftUI

/// The measured height of the themed tab bar overlay.
private struct AppTabBarHeightKey: EnvironmentKey {
    /// No measured height before the shell lays out.
    static var defaultValue: CGFloat? { nil }
}

extension EnvironmentValues {
    // swiftformat:disable environmentEntry - reason: lint policy requires doc comments and iOS 17 deployment target cannot use the iOS 18 @Entry macro
    /// The measured height of the themed tab bar overlay, when available.
    var appTabBarHeight: CGFloat? {
        get { self[AppTabBarHeightKey.self] }
        set { self[AppTabBarHeightKey.self] = newValue }
    }
    // swiftformat:enable environmentEntry
}

/// Reserves the themed tab bar's height below scrollable content.
private struct TabBarClearanceModifier: ViewModifier {
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The rendered tab bar height reported by the shell.
    @Environment(\.appTabBarHeight) private var measuredHeight

    /// Adds the tab bar height as a bottom safe-area inset.
    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: measuredHeight ?? theme.layout.tabBarHeight)
        }
    }
}

extension View {
    /// Keeps scrollable content clear of the themed tab bar overlay.
    func tabBarClearance() -> some View {
        modifier(TabBarClearanceModifier())
    }
}
