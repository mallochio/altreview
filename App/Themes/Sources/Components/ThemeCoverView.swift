import SwiftUI

/// Color-blocked paper cover used by Tempo tiles and rows.
struct ThemeCoverView: View {
    /// Cover topic label.
    let topic: String
    /// Large cover initials.
    let initials: String
    /// Reading time label.
    let readTime: String
    /// Index into the theme cover color list.
    let fillIndex: Int
    /// Active theme from the environment.
    @Environment(\.theme) var theme

    /// The cover block.
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(topic.uppercased())
                .font(theme.typography.font(for: .meta))
                .tracking(theme.typography.tracking(for: .meta))
                .foregroundStyle(theme.palette.textPrimary.opacity(0.78))
                .lineLimit(1)
            Spacer(minLength: 4)
            Text(initials)
                .font(theme.typography.font(for: .coverInitials))
                .tracking(theme.typography.tracking(for: .coverInitials))
                .foregroundStyle(theme.palette.textPrimary)
                .lineLimit(1)
            Spacer(minLength: 4)
            Text(readTime)
                .font(theme.typography.font(for: .meta))
                .tracking(theme.typography.tracking(for: .meta))
                .foregroundStyle(theme.palette.textPrimary.opacity(0.78))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(fillColor, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityHidden(true)
    }

    /// Resolved cover fill color.
    private var fillColor: Color {
        let colors = theme.palette.coverColors
        guard !colors.isEmpty else { return theme.palette.surface }
        return colors[abs(fillIndex) % colors.count]
    }
}
