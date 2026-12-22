import SwiftUI

extension ThemeLayout {
    /// Margin spacing, shape, and control metrics.
    static let margin = ThemeLayout(
        spacingScale: [4, 8, 12, 16, 20, 24, 32, 40, 48],
        contentInset: 20,
        readInset: 24,
        cardCornerRadius: 16,
        sheetCornerRadius: 34,
        controlCornerRadius: 12,
        fieldCornerRadius: 12,
        chipCornerRadius: 999,
        searchCornerRadius: 14,
        searchHeight: 48,
        primaryButtonHeight: 50,
        minTapTarget: 44,
        fieldHeight: 48,
        cardPadding: 20,
        sectionSpacing: 24,
        gridSpacing: 12,
        listRowSpacing: 0,
        toastBottomInset: 62,
        tabBarStyle: .standard,
        tabBarHeight: 59,
        buttonIsCapsule: false,
        iconButtonShape: .circle,
        searchBorderWidth: 1,
        cardBorderWidth: 1,
        cardShadowColor: Color(hex: 0x101828, opacity: 0.32),
        cardShadowRadius: 22,
        cardShadowY: 16,
        floatingShadowColor: Color(hex: 0x101828, opacity: 0.22),
        floatingShadowRadius: 18,
        floatingShadowY: 10
    )
}
