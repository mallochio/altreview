import SwiftUI

/// Semantic color tokens for one altreview theme.
public struct ThemePalette: Sendable {
    /// Primary app background.
    public let background: Color
    /// Card and row surface.
    public let surface: Color
    /// Secondary raised surface.
    public let surfaceSecondary: Color
    /// Primary text.
    public let textPrimary: Color
    /// Secondary body text such as authors and abstracts.
    public let textSecondary: Color
    /// Muted metadata text.
    public let textMuted: Color
    /// Primary accent for interactive controls.
    public let accent: Color
    /// Accent tuned for text on the background.
    public let accentText: Color
    /// Text or icon color on an accent fill.
    public let accentForeground: Color
    /// Soft accent tint for blocks and highlights.
    public let accentSoft: Color
    /// Highlighter fill.
    public let highlight: Color
    /// Text on the highlighter fill.
    public let highlightForeground: Color
    /// Destructive action color.
    public let danger: Color
    /// Success and confirmation color.
    public let success: Color
    /// Secondary signal hue.
    public let secondaryAccent: Color
    /// Stage color surrounding device mockups.
    public let stage: Color
    /// Color-blocked cover fills.
    public let coverColors: [Color]
    /// Hairline separators and borders.
    public let line: Color
    /// Visible focus ring tint.
    public let focusRing: Color
    /// Sheet background.
    public let sheetBackground: Color
    /// Soft sheet block background.
    public let sheetSoft: Color
    /// Sheet separator and field border.
    public let sheetLine: Color
    /// Form field background.
    public let fieldBackground: Color
    /// Sheet grabber tint.
    public let grabber: Color
    /// Checkbox outline tint.
    public let checkLine: Color
    /// Toast background.
    public let toastBackground: Color
    /// Toast text.
    public let toastForeground: Color
    /// Text selection background.
    public let selectionBackground: Color
    /// Text selection foreground.
    public let selectionText: Color
    /// Modal scrim.
    public let scrim: Color
    /// Translucent navigation bar background.
    public let navBackground: Color
    /// Tab bar background.
    public let tabBarBackground: Color
    /// Active tab pill background.
    public let tabBarActiveBackground: Color
    /// Active tab foreground.
    public let tabBarActiveForeground: Color
    /// Inactive tab foreground.
    public let tabBarInactive: Color
    /// Tab badge background.
    public let tabBarBadgeBackground: Color
    /// Tab badge foreground.
    public let tabBarBadgeForeground: Color
    /// Primary button fill.
    public let primaryButtonBackground: Color
    /// Primary button foreground.
    public let primaryButtonForeground: Color
    /// Sheet save button fill.
    public let saveButtonBackground: Color
    /// Sheet save button foreground.
    public let saveButtonForeground: Color
    /// Selected chip and control fill.
    public let selectedControlBackground: Color
    /// Selected chip and control foreground.
    public let selectedControlForeground: Color
    /// Inactive chip fill.
    public let chipBackground: Color
    /// Inactive chip foreground.
    public let chipForeground: Color
    /// Brand mark tile background.
    public let markBackground: Color
    /// Brand mark page stroke.
    public let markInk: Color
    /// Brand mark check stroke.
    public let markAccent: Color
}
