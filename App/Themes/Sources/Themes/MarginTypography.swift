import SwiftUI

extension ThemeTypography {
    /// Margin typography: Literata display and Manrope interface.
    static let margin = ThemeTypography(specs: [
        .wordmark: ThemeFontSpec(name: "Literata-Bold", size: 21, relativeTo: .headline, trackingEm: -0.02, lineHeightMultiple: 1.1),
        .screenTitle: ThemeFontSpec(name: "Literata-SemiBold", size: 37, relativeTo: .largeTitle, trackingEm: -0.035, lineHeightMultiple: 1.04),
        .readTitle: ThemeFontSpec(name: "Literata-SemiBold", size: 36, relativeTo: .largeTitle, trackingEm: -0.035, lineHeightMultiple: 1.06),
        .heroTitle: ThemeFontSpec(name: "Literata-SemiBold", size: 31, relativeTo: .title, trackingEm: -0.03, lineHeightMultiple: 1.07),
        .sectionTitle: ThemeFontSpec(name: "Literata-SemiBold", size: 22, relativeTo: .title2, trackingEm: -0.02, lineHeightMultiple: 1.15),
        .cardTitle: ThemeFontSpec(name: "Literata-SemiBold", size: 19, relativeTo: .headline, trackingEm: -0.018, lineHeightMultiple: 1.24),
        .taskTitle: ThemeFontSpec(name: "Manrope-SemiBold", size: 15.5, relativeTo: .headline, trackingEm: -0.01, lineHeightMultiple: 1.25),
        .body: ThemeFontSpec(name: "Literata-Regular", size: 16.5, relativeTo: .body, trackingEm: 0, lineHeightMultiple: 1.68),
        .uiBody: ThemeFontSpec(name: "Manrope-Medium", size: 15, relativeTo: .body, trackingEm: -0.01, lineHeightMultiple: 1.4),
        .callout: ThemeFontSpec(name: "Literata-Medium", size: 19.5, relativeTo: .title3, trackingEm: -0.01, lineHeightMultiple: 1.45),
        .subheadline: ThemeFontSpec(name: "Manrope-Medium", size: 12.5, relativeTo: .subheadline, trackingEm: 0, lineHeightMultiple: 1.35),
        .footnote: ThemeFontSpec(name: "Manrope-Medium", size: 13, relativeTo: .footnote, trackingEm: 0, lineHeightMultiple: 1.35),
        .caption: ThemeFontSpec(name: "Manrope-SemiBold", size: 12, relativeTo: .caption, trackingEm: 0, lineHeightMultiple: 1.3),
        .meta: ThemeFontSpec(name: "Manrope-Bold", size: 10.5, relativeTo: .caption, trackingEm: 0.075, lineHeightMultiple: 1.2),
        .mono: ThemeFontSpec(name: "Manrope-Medium", size: 12, relativeTo: .footnote, trackingEm: 0, lineHeightMultiple: 1.3),
        .index: ThemeFontSpec(name: "Literata-Italic", size: 15, relativeTo: .subheadline, trackingEm: -0.01, lineHeightMultiple: 1.0),
        .button: ThemeFontSpec(name: "Manrope-Bold", size: 14.5, relativeTo: .callout, trackingEm: 0, lineHeightMultiple: 1.2),
        .field: ThemeFontSpec(name: "Manrope-Medium", size: 16, relativeTo: .body, trackingEm: 0, lineHeightMultiple: 1.3),
        .dropCap: ThemeFontSpec(name: "Literata-SemiBold", size: 50, relativeTo: .largeTitle, trackingEm: -0.02, lineHeightMultiple: 0.9),
        .countdownTime: ThemeFontSpec(name: "Literata-SemiBold", size: 27, relativeTo: .title, trackingEm: -0.02, lineHeightMultiple: 1.12),
        .sheetTitle: ThemeFontSpec(name: "Literata-SemiBold", size: 19, relativeTo: .headline, trackingEm: -0.015, lineHeightMultiple: 1.2),
        .statusPill: ThemeFontSpec(name: "Manrope-Bold", size: 10.5, relativeTo: .caption, trackingEm: 0.09, lineHeightMultiple: 1.1),
        .chip: ThemeFontSpec(name: "Manrope-SemiBold", size: 13, relativeTo: .subheadline, trackingEm: 0, lineHeightMultiple: 1.1),
        .gistLabel: ThemeFontSpec(name: "Manrope-Bold", size: 10.5, relativeTo: .caption, trackingEm: 0.09, lineHeightMultiple: 1.1),
        .keyPoint: ThemeFontSpec(name: "Manrope-Medium", size: 14, relativeTo: .callout, trackingEm: 0, lineHeightMultiple: 1.45),
        .coverInitials: ThemeFontSpec(name: "Literata-SemiBold", size: 43, relativeTo: .largeTitle, trackingEm: -0.04, lineHeightMultiple: 0.85),
        .stat: ThemeFontSpec(name: "Literata-SemiBold", size: 30, relativeTo: .title, trackingEm: -0.02, lineHeightMultiple: 1.05),
    ])
}
