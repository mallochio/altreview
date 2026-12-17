import SwiftUI

extension ThemeMotion {
    /// Nocturne motion: compact decelerating entrance with crisp feedback.
    static let nocturne = ThemeMotion(
        screenEnterDuration: 0.36,
        screenEnterOffset: 14,
        screenEnterScale: 1,
        screenEnterBounce: 0,
        pressDuration: 0.16,
        pressScale: 0.985,
        iconPressScale: 0.94,
        tabDuration: 0.45,
        tabBounce: 0.06,
        toastDuration: 0.3,
        toastBounce: 0.1,
        sheetDuration: 0.42,
        themeSwitchDuration: 0.25,
        numericDuration: 0.24
    )
}
