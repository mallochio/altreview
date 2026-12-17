import SwiftUI

/// Miniature palette preview shown beside each theme picker row.
struct ThemePalettePreview: View {
    /// Theme represented by the preview.
    let theme: Theme

    /// Renders the miniature layout sample.
    var body: some View {
        content
            .frame(width: 56, height: 56)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(theme.palette.line, lineWidth: 1)
            )
            .accessibilityHidden(true)
    }

    /// Miniature layout content.
    private var content: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(theme.palette.background)
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(theme.palette.accent)
                        .frame(width: 8, height: 8)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(theme.palette.textPrimary.opacity(0.7))
                        .frame(width: 20, height: 4)
                }
                RoundedRectangle(cornerRadius: 4)
                    .fill(theme.palette.surface)
                    .frame(height: 18)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(theme.palette.line, lineWidth: 1)
                    )
                RoundedRectangle(cornerRadius: 2)
                    .fill(theme.palette.highlight)
                    .frame(width: 28, height: 5)
            }
            .padding(8)
        }
    }
}
