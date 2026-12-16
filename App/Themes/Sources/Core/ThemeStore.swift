import Foundation
import Observation

/// Persists the selected altreview theme in UserDefaults.
@MainActor
@Observable
public final class ThemeStore {
    /// UserDefaults key that stores the selected theme raw value.
    public static let storageKey = "altreview.theme.v1"

    /// Defaults store used for persistence.
    private let defaults: UserDefaults

    /// Backing storage observed by SwiftUI.
    private var storedTheme: Theme

    /// Currently selected theme, persisted on every change.
    public var theme: Theme {
        get { storedTheme }
        set {
            storedTheme = newValue
            defaults.set(newValue.rawValue, forKey: Self.storageKey)
        }
    }

    /// Creates a store reading the persisted theme or defaulting to Margin.
    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let rawValue = defaults.string(forKey: Self.storageKey)
        storedTheme = rawValue.flatMap(Theme.init(rawValue:)) ?? .margin
    }
}
