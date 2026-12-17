import SwiftUI

/// The altreview application entry point.
@main
struct AltReviewApp: App {
    /// The shared theme store.
    @State private var themeStore = ThemeStore()
    /// The shared application model.
    @State private var model = AppModel()

    /// The application's main window scene.
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(themeStore)
                .environment(model)
        }
    }
}
