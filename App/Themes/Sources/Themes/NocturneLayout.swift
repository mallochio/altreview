import SwiftUI

extension ThemeLayout {
    /// Nocturne spacing, shape, and control metrics.
    static let nocturne = ThemeLayout(
        spacingScale: [4, 8, 12, 16, 20, 24, 32, 40, 48],
        contentInset: 20,
        readInset: 22,
        cardCornerRadius: 16,
        sheetCornerRadius: 34,
        controlCornerRadius: 12,
        fieldCornerRadius: 12,
        chipCornerRadius: 9,
        searchCornerRadius: 12,
        searchHeight: 48,
        primaryButtonHeight: 50,
        minTapTarget: 44,
        fieldHeight: 46,
        cardPadding: 16,
        sectionSpacing: 22,
        gridSpacing: 12,
        listRowSpacing: 0,
        toastBottomInset: 62,
        tabBarStyle: .standard,
        tabBarHeight: 59,
        buttonIsCapsule: false,
        iconButtonShape: .roundedRectangle(radius: 12),
        searchBorderWidth: 1,
        cardBorderWidth: 1,
        cardShadowColor: .clear,
        cardShadowRadius: 0,
        cardShadowY: 0,
        floatingShadowColor: Color(hex: 0x000000, opacity: 0.5),
        floatingShadowRadius: 24,
        floatingShadowY: 16
    )
}
