import SwiftUI

/// Spacing, shape, and control metrics for one altreview theme.
public struct ThemeLayout: Sendable {
    /// Four-point spacing scale in points.
    public let spacingScale: [CGFloat]
    /// Horizontal inset for primary screens.
    public let contentInset: CGFloat
    /// Horizontal inset for reading screens.
    public let readInset: CGFloat
    /// Card corner radius.
    public let cardCornerRadius: CGFloat
    /// Sheet corner radius.
    public let sheetCornerRadius: CGFloat
    /// Standard control corner radius.
    public let controlCornerRadius: CGFloat
    /// Form field corner radius.
    public let fieldCornerRadius: CGFloat
    /// Topic chip corner radius.
    public let chipCornerRadius: CGFloat
    /// Search field corner radius.
    public let searchCornerRadius: CGFloat
    /// Search field height.
    public let searchHeight: CGFloat
    /// Primary button height.
    public let primaryButtonHeight: CGFloat
    /// Minimum accessible tap target.
    public let minTapTarget: CGFloat
    /// Date and form field height.
    public let fieldHeight: CGFloat
    /// Internal card padding.
    public let cardPadding: CGFloat
    /// Vertical spacing between major sections.
    public let sectionSpacing: CGFloat
    /// Grid gap for shelf layouts.
    public let gridSpacing: CGFloat
    /// Gap between individual task cards.
    public let listRowSpacing: CGFloat
    /// Bottom inset that clears the tab bar for toasts.
    public let toastBottomInset: CGFloat
    /// Tab bar treatment for the theme.
    public let tabBarStyle: ThemeTabBarStyle
    /// Tab bar height above the bottom safe area.
    public let tabBarHeight: CGFloat
    /// Whether primary buttons use a capsule shape.
    public let buttonIsCapsule: Bool
    /// Shape used by circular or rounded icon buttons.
    public let iconButtonShape: ThemeIconShape
    /// Search field border width.
    public let searchBorderWidth: CGFloat
    /// Card border width.
    public let cardBorderWidth: CGFloat
    /// Card shadow tint.
    public let cardShadowColor: Color
    /// Card shadow blur radius.
    public let cardShadowRadius: CGFloat
    /// Card shadow vertical offset.
    public let cardShadowY: CGFloat
    /// Floating element shadow tint.
    public let floatingShadowColor: Color
    /// Floating element shadow blur radius.
    public let floatingShadowRadius: CGFloat
    /// Floating element shadow vertical offset.
    public let floatingShadowY: CGFloat
}
