import SwiftUI

extension ThemeTypography {
    /// Tempo typography: Gabarito display and Onest interface.
    static let tempo = ThemeTypography(specs: [
        .wordmark: ThemeFontSpec(name: "Gabarito-Bold", size: 26, relativeTo: .title2, trackingEm: -0.045, lineHeightMultiple: 1.0),
        .screenTitle: ThemeFontSpec(name: "Gabarito-Bold", size: 41, relativeTo: .largeTitle, trackingEm: -0.05, lineHeightMultiple: 0.96),
        .readTitle: ThemeFontSpec(name: "Gabarito-Bold", size: 39, relativeTo: .largeTitle, trackingEm: -0.05, lineHeightMultiple: 0.97),
        .heroTitle: ThemeFontSpec(name: "Gabarito-Bold", size: 35, relativeTo: .title, trackingEm: -0.045, lineHeightMultiple: 0.97),
        .sectionTitle: ThemeFontSpec(name: "Gabarito-Bold", size: 25, relativeTo: .title2, trackingEm: -0.035, lineHeightMultiple: 1.05),
        .cardTitle: ThemeFontSpec(name: "Gabarito-Bold", size: 17.5, relativeTo: .headline, trackingEm: -0.025, lineHeightMultiple: 1.2),
        .taskTitle: ThemeFontSpec(name: "Gabarito-Bold", size: 20, relativeTo: .headline, trackingEm: -0.03, lineHeightMultiple: 1.06),
        .body: ThemeFontSpec(name: "Onest-Regular", size: 15.5, relativeTo: .body, trackingEm: 0, lineHeightMultiple: 1.66),
        .uiBody: ThemeFontSpec(name: "Onest-Medium", size: 14.5, relativeTo: .body, trackingEm: 0, lineHeightMultiple: 1.45),
        .callout: ThemeFontSpec(name: "Gabarito-SemiBold", size: 21, relativeTo: .title3, trackingEm: -0.02, lineHeightMultiple: 1.18),
        .subheadline: ThemeFontSpec(name: "Onest-SemiBold", size: 12.5, relativeTo: .subheadline, trackingEm: 0, lineHeightMultiple: 1.35),
        .footnote: ThemeFontSpec(name: "Onest-Medium", size: 13, relativeTo: .footnote, trackingEm: 0, lineHeightMultiple: 1.35),
        .caption: ThemeFontSpec(name: "Onest-SemiBold", size: 12, relativeTo: .caption, trackingEm: 0, lineHeightMultiple: 1.3),
        .meta: ThemeFontSpec(name: "Onest-Bold", size: 10.5, relativeTo: .caption, trackingEm: 0.07, lineHeightMultiple: 1.2),
        .mono: ThemeFontSpec(name: "Onest-SemiBold", size: 11, relativeTo: .footnote, trackingEm: 0, lineHeightMultiple: 1.25),
        .index: ThemeFontSpec(name: "Gabarito-ExtraBold", size: 14, relativeTo: .subheadline, trackingEm: -0.03, lineHeightMultiple: 1.0),
        .button: ThemeFontSpec(name: "Onest-Bold", size: 15, relativeTo: .callout, trackingEm: 0, lineHeightMultiple: 1.2),
        .field: ThemeFontSpec(name: "Onest-Medium", size: 16, relativeTo: .body, trackingEm: 0, lineHeightMultiple: 1.3),
        .dropCap: ThemeFontSpec(name: "Gabarito-ExtraBold", size: 50, relativeTo: .largeTitle, trackingEm: -0.04, lineHeightMultiple: 0.9),
        .countdownTime: ThemeFontSpec(name: "Gabarito-Bold", size: 23, relativeTo: .title, trackingEm: -0.03, lineHeightMultiple: 1.05),
        .sheetTitle: ThemeFontSpec(name: "Gabarito-Bold", size: 23, relativeTo: .headline, trackingEm: -0.03, lineHeightMultiple: 1.1),
        .statusPill: ThemeFontSpec(name: "Onest-Bold", size: 12, relativeTo: .caption, trackingEm: 0, lineHeightMultiple: 1.1),
        .chip: ThemeFontSpec(name: "Onest-SemiBold", size: 13, relativeTo: .subheadline, trackingEm: 0, lineHeightMultiple: 1.1),
        .gistLabel: ThemeFontSpec(name: "Onest-Bold", size: 10.5, relativeTo: .caption, trackingEm: 0.07, lineHeightMultiple: 1.1),
        .keyPoint: ThemeFontSpec(name: "Onest-Medium", size: 14, relativeTo: .callout, trackingEm: 0, lineHeightMultiple: 1.45),
        .coverInitials: ThemeFontSpec(name: "Gabarito-ExtraBold", size: 43, relativeTo: .largeTitle, trackingEm: -0.065, lineHeightMultiple: 0.78),
        .stat: ThemeFontSpec(name: "Gabarito-Bold", size: 30, relativeTo: .title, trackingEm: -0.03, lineHeightMultiple: 1.05),
    ])
}
