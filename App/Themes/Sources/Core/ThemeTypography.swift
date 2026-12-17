import SwiftUI

/// Typography tokens for one altreview theme.
public struct ThemeTypography: Sendable {
    /// Font specifications keyed by semantic role.
    private let specs: [ThemeFontRole: ThemeFontSpec]

    /// Creates typography tokens from a role table.
    public init(specs: [ThemeFontRole: ThemeFontSpec]) {
        self.specs = specs
    }

    /// Font specification for a semantic role.
    public func spec(for role: ThemeFontRole) -> ThemeFontSpec {
        guard let spec = specs[role] else {
            return ThemeFontSpec(
                name: "System",
                size: 17,
                relativeTo: .body,
                trackingEm: 0,
                lineHeightMultiple: 1.3
            )
        }
        return spec
    }

    /// SwiftUI font for a semantic role.
    public func font(for role: ThemeFontRole) -> Font {
        spec(for: role).font
    }

    /// Letter spacing in points for a semantic role.
    public func tracking(for role: ThemeFontRole) -> CGFloat {
        spec(for: role).tracking
    }

    /// Extra line spacing in points for a semantic role.
    public func lineSpacing(for role: ThemeFontRole) -> CGFloat {
        spec(for: role).lineSpacing
    }

    /// Display font for top-level screen titles.
    public var display: Font { font(for: .screenTitle) }
    /// Large title font for cover stories and heroes.
    public var largeTitle: Font { font(for: .heroTitle) }
    /// Title font for section headings.
    public var title: Font { font(for: .sectionTitle) }
    /// Headline font for prominent labels.
    public var headline: Font { font(for: .taskTitle) }
    /// Interface body font.
    public var body: Font { font(for: .uiBody) }
    /// Long-form reading body font.
    public var serifBody: Font { font(for: .body) }
    /// Callout and gist font.
    public var callout: Font { font(for: .callout) }
    /// Subheadline font for authors and supporting labels.
    public var subheadline: Font { font(for: .subheadline) }
    /// Footnote font.
    public var footnote: Font { font(for: .footnote) }
    /// Caption font.
    public var caption: Font { font(for: .caption) }
    /// Monospaced metadata font.
    public var mono: Font { font(for: .mono) }
    /// Paper row title font.
    public var rowTitle: Font { font(for: .cardTitle) }
    /// Reading screen title font.
    public var readTitle: Font { font(for: .readTitle) }
    /// Sheet title font.
    public var sheetTitle: Font { font(for: .sheetTitle) }
    /// Brand wordmark font.
    public var wordmark: Font { font(for: .wordmark) }
    /// Metadata label font.
    public var meta: Font { font(for: .meta) }
    /// Row index numeral font.
    public var index: Font { font(for: .index) }
    /// Button label font.
    public var button: Font { font(for: .button) }
    /// Form field input font.
    public var field: Font { font(for: .field) }
    /// Drop cap font.
    public var dropCap: Font { font(for: .dropCap) }
    /// Countdown time font.
    public var countdownTime: Font { font(for: .countdownTime) }
    /// Status pill font.
    public var statusPill: Font { font(for: .statusPill) }
    /// Topic chip font.
    public var chip: Font { font(for: .chip) }
    /// Gist card label font.
    public var gistLabel: Font { font(for: .gistLabel) }
    /// Key point body font.
    public var keyPoint: Font { font(for: .keyPoint) }
    /// Cover initials font.
    public var coverInitials: Font { font(for: .coverInitials) }
    /// Large statistic font.
    public var stat: Font { font(for: .stat) }
}
