import SwiftUI

extension ThemeMotion {
    /// Tempo motion: playful spring entrance and tactile press feedback.
    static let tempo = ThemeMotion(
        screenEnterDuration: 0.4,
        screenEnterOffset: 10,
        screenEnterScale: 0.985,
        screenEnterBounce: 0.08,
        pressDuration: 0.22,
        pressScale: 0.985,
        iconPressScale: 0.94,
        tabDuration: 0.45,
        tabBounce: 0.1,
        toastDuration: 0.3,
        toastBounce: 0.1,
        sheetDuration: 0.42,
        themeSwitchDuration: 0.25,
        numericDuration: 0.28
    )
}
