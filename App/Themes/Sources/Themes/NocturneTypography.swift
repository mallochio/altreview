import SwiftUI

extension ThemeTypography {
    /// Nocturne typography: Bricolage Grotesque display, Geist interface, JetBrains Mono metadata.
    static let nocturne = ThemeTypography(specs: [
        .wordmark: ThemeFontSpec(name: "JetBrainsMono-Bold", size: 11, relativeTo: .caption, trackingEm: 0.16, lineHeightMultiple: 1.1),
        .screenTitle: ThemeFontSpec(name: "BricolageGrotesque-SemiBold", size: 45, relativeTo: .largeTitle, trackingEm: -0.05, lineHeightMultiple: 0.9),
        .readTitle: ThemeFontSpec(name: "BricolageGrotesque-SemiBold", size: 37, relativeTo: .largeTitle, trackingEm: -0.045, lineHeightMultiple: 0.98),
        .heroTitle: ThemeFontSpec(name: "BricolageGrotesque-SemiBold", size: 34, relativeTo: .title, trackingEm: -0.04, lineHeightMultiple: 1.0),
        .sectionTitle: ThemeFontSpec(name: "BricolageGrotesque-SemiBold", size: 24, relativeTo: .title2, trackingEm: -0.03, lineHeightMultiple: 1.05),
        .cardTitle: ThemeFontSpec(name: "BricolageGrotesque-Medium", size: 19, relativeTo: .headline, trackingEm: -0.018, lineHeightMultiple: 1.16),
        .taskTitle: ThemeFontSpec(name: "BricolageGrotesque-Medium", size: 18, relativeTo: .headline, trackingEm: -0.018, lineHeightMultiple: 1.15),
        .body: ThemeFontSpec(name: "Geist-Regular", size: 15.5, relativeTo: .body, trackingEm: 0, lineHeightMultiple: 1.65),
        .uiBody: ThemeFontSpec(name: "Geist-Regular", size: 14.5, relativeTo: .body, trackingEm: 0, lineHeightMultiple: 1.45),
        .callout: ThemeFontSpec(name: "BricolageGrotesque-Medium", size: 20, relativeTo: .title3, trackingEm: -0.015, lineHeightMultiple: 1.28),
        .subheadline: ThemeFontSpec(name: "Geist-Medium", size: 13.5, relativeTo: .subheadline, trackingEm: 0, lineHeightMultiple: 1.4),
        .footnote: ThemeFontSpec(name: "Geist-Regular", size: 12.5, relativeTo: .footnote, trackingEm: 0, lineHeightMultiple: 1.35),
        .caption: ThemeFontSpec(name: "Geist-Medium", size: 11, relativeTo: .caption, trackingEm: 0, lineHeightMultiple: 1.25),
        .meta: ThemeFontSpec(name: "JetBrainsMono-Medium", size: 9.5, relativeTo: .caption, trackingEm: 0.09, lineHeightMultiple: 1.2),
        .mono: ThemeFontSpec(name: "JetBrainsMono-Medium", size: 11, relativeTo: .footnote, trackingEm: 0.02, lineHeightMultiple: 1.25),
        .index: ThemeFontSpec(name: "JetBrainsMono-SemiBold", size: 10, relativeTo: .caption, trackingEm: 0.02, lineHeightMultiple: 1.0),
        .button: ThemeFontSpec(name: "JetBrainsMono-Bold", size: 12, relativeTo: .callout, trackingEm: 0.08, lineHeightMultiple: 1.1),
        .field: ThemeFontSpec(name: "Geist-Medium", size: 16, relativeTo: .body, trackingEm: 0, lineHeightMultiple: 1.3),
        .dropCap: ThemeFontSpec(name: "BricolageGrotesque-SemiBold", size: 50, relativeTo: .largeTitle, trackingEm: -0.03, lineHeightMultiple: 0.9),
        .countdownTime: ThemeFontSpec(name: "BricolageGrotesque-SemiBold", size: 26, relativeTo: .title, trackingEm: -0.03, lineHeightMultiple: 1.05),
        .sheetTitle: ThemeFontSpec(name: "BricolageGrotesque-SemiBold", size: 20, relativeTo: .headline, trackingEm: -0.02, lineHeightMultiple: 1.15),
        .statusPill: ThemeFontSpec(name: "JetBrainsMono-SemiBold", size: 9.5, relativeTo: .caption, trackingEm: 0.08, lineHeightMultiple: 1.1),
        .chip: ThemeFontSpec(name: "JetBrainsMono-SemiBold", size: 10, relativeTo: .subheadline, trackingEm: 0.06, lineHeightMultiple: 1.1),
        .gistLabel: ThemeFontSpec(name: "JetBrainsMono-Medium", size: 9.5, relativeTo: .caption, trackingEm: 0.11, lineHeightMultiple: 1.1),
        .keyPoint: ThemeFontSpec(name: "Geist-Regular", size: 14, relativeTo: .callout, trackingEm: 0, lineHeightMultiple: 1.5),
        .coverInitials: ThemeFontSpec(name: "BricolageGrotesque-SemiBold", size: 43, relativeTo: .largeTitle, trackingEm: -0.05, lineHeightMultiple: 0.85),
        .stat: ThemeFontSpec(name: "BricolageGrotesque-SemiBold", size: 34, relativeTo: .title, trackingEm: -0.04, lineHeightMultiple: 0.9),
    ])
}
