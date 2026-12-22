import SwiftUI

/// Masks scrolling content behind the status bar on screens with hidden navigation bars.
struct StatusBarBackdrop: View {
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the themed backdrop across the top safe area.
    var body: some View {
        GeometryReader { proxy in
            theme.palette.background
                .frame(height: proxy.safeAreaInsets.top)
                .frame(maxWidth: .infinity, alignment: .top)
                .ignoresSafeArea(edges: .top)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
