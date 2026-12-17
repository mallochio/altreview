import SwiftUI

extension ThemeMotion {
    /// Margin motion: calm decelerating entrance and snappy controls.
    static let margin = ThemeMotion(
        screenEnterDuration: 0.36,
        screenEnterOffset: 10,
        screenEnterScale: 1,
        screenEnterBounce: 0,
        pressDuration: 0.16,
        pressScale: 0.985,
        iconPressScale: 0.94,
        tabDuration: 0.45,
        tabBounce: 0.08,
        toastDuration: 0.3,
        toastBounce: 0.12,
        sheetDuration: 0.42,
        themeSwitchDuration: 0.25,
        numericDuration: 0.24
    )
}
