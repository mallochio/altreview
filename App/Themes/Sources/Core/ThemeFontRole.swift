import SwiftUI

/// Semantic typography roles shared across the three themes.
public enum ThemeFontRole: Hashable, Sendable {
    /// Brand wordmark.
    case wordmark
    /// Top-level screen title.
    case screenTitle
    /// Reading screen title.
    case readTitle
    /// Cover story and hero title.
    case heroTitle
    /// Section heading.
    case sectionTitle
    /// Paper and tile title.
    case cardTitle
    /// Task row title.
    case taskTitle
    /// Long-form reading body.
    case body
    /// Interface body copy.
    case uiBody
    /// Gist quote and supporting callout.
    case callout
    /// Authors and supporting labels.
    case subheadline
    /// Small supporting copy.
    case footnote
    /// Compact captions.
    case caption
    /// Uppercase metadata labels.
    case meta
    /// Monospaced metadata and counters.
    case mono
    /// Row index numerals.
    case index
    /// Button labels.
    case button
    /// Form field input text.
    case field
    /// Drop cap letter.
    case dropCap
    /// Countdown and task time text.
    case countdownTime
    /// Sheet titles.
    case sheetTitle
    /// Status pill labels.
    case statusPill
    /// Topic and filter chips.
    case chip
    /// Gist card labels.
    case gistLabel
    /// Key point body text.
    case keyPoint
    /// Color-blocked cover initials.
    case coverInitials
    /// Large numeric statistics.
    case stat
}
