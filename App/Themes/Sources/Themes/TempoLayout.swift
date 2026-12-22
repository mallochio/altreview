import SwiftUI

extension ThemeLayout {
    /// Tempo spacing, shape, and control metrics.
    static let tempo = ThemeLayout(
        spacingScale: [4, 8, 12, 16, 20, 24, 32, 40, 48],
        contentInset: 20,
        readInset: 22,
        cardCornerRadius: 16,
        sheetCornerRadius: 34,
        controlCornerRadius: 16,
        fieldCornerRadius: 16,
        chipCornerRadius: 999,
        searchCornerRadius: 16,
        searchHeight: 48,
        primaryButtonHeight: 50,
        minTapTarget: 44,
        fieldHeight: 48,
        cardPadding: 20,
        sectionSpacing: 24,
        gridSpacing: 12,
        listRowSpacing: 10,
        toastBottomInset: 92,
        tabBarStyle: .floatingDock,
        tabBarHeight: 74,
        buttonIsCapsule: true,
        iconButtonShape: .circle,
        searchBorderWidth: 1.5,
        cardBorderWidth: 1,
        cardShadowColor: Color(hex: 0x201C15, opacity: 0.18),
        cardShadowRadius: 14,
        cardShadowY: 8,
        floatingShadowColor: Color(hex: 0x201C15, opacity: 0.55),
        floatingShadowRadius: 18,
        floatingShadowY: 16
    )
}
