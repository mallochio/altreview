import SwiftUI

/// Renders the altreview mark and wordmark in the active theme.
public struct WordmarkView: View {
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates the wordmark view.
    public init() {}

    /// The mark and wordmark lockup.
    public var body: some View {
        HStack(spacing: 8) {
            AltReviewMark(size: theme == .nocturne ? 32 : 34)
            Text(theme == .nocturne ? "ALTREVIEW" : "altreview")
                .font(theme.typography.font(for: .wordmark))
                .tracking(theme.typography.tracking(for: .wordmark))
                .foregroundStyle(theme.palette.textPrimary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("altreview")
        .accessibilityAddTraits(.isHeader)
    }
}
