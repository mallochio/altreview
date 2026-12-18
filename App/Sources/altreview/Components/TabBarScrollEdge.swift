import SwiftUI

/// Scroll edge treatment for root screens that sit above the tab bar.
extension View {
    /// Ends scrolling content at a nearly opaque boundary behind the tab bar.
    ///
    /// On iOS 26 and later the tab bar floats over the content, and the default
    /// soft edge lets cards read through it. The hard style keeps them clear of
    /// the bar at every device size and text size, since it follows the bar's
    /// safe area. Earlier systems keep their own bar background.
    @ViewBuilder
    func tabBarScrollEdge() -> some View {
        if #available(iOS 26.0, *) {
            scrollEdgeEffectStyle(.hard, for: .bottom)
        } else {
            self
        }
    }
}
