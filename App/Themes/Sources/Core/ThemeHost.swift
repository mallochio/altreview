import SwiftUI

/// Root container that owns a ThemeStore and injects the theme environment.
@MainActor
public struct ThemeHost<Content: View>: View {
    /// Persisted theme store shared with the app.
    @State private var store: ThemeStore

    /// Root content rendered under the active theme.
    private let content: Content

    /// Creates a host with an optional shared store and root content.
    public init(store: ThemeStore? = nil, @ViewBuilder content: () -> Content) {
        _store = State(initialValue: store ?? ThemeStore())
        self.content = content()
    }

    /// The hosted content with theme and store injected.
    public var body: some View {
        content
            .environment(store)
            .theme(store.theme)
    }
}
