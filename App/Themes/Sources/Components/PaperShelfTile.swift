import AltReviewKit
import SwiftUI

/// Two-column Tempo shelf tile with a color-blocked cover.
public struct PaperShelfTile: View {
    /// Paper displayed by the tile.
    public let paper: Paper
    /// Whether the paper is saved locally.
    public let isSaved: Bool
    /// Action to open the paper.
    public let onOpen: () -> Void
    /// Action to toggle the saved state.
    public let onToggleSaved: () -> Void
    /// Active theme from the environment.
    @Environment(\.theme) var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    /// The themed shelf tile.
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            coverButton
            HStack(alignment: .top, spacing: 4) {
                infoButton
                saveButton
            }
        }
        .padding(8)
        .background(theme.palette.surface, in: cardShape)
        .overlay(cardShape.stroke(theme.palette.line, lineWidth: 1))
    }

    /// Derived display values for the paper.
    private var presentation: PaperPresentation {
        PaperPresentation(paper: paper)
    }

    /// Color-blocked cover button.
    private var coverButton: some View {
        Button(action: onOpen) {
            ThemeCoverView(
                topic: presentation.topic,
                initials: presentation.initials,
                readTime: presentation.readTime,
                fillIndex: presentation.coverIndex
            )
            .frame(height: 88)
        }
        .buttonStyle(ThemePressButtonStyle(
            scale: reduceMotion ? 1 : 0.98,
            animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
        ))
        .accessibilityLabel("Open \(paper.title)")
    }

    /// Title, authors, and metadata button.
    private var infoButton: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 4) {
                Text(paper.title)
                    .font(theme.typography.font(for: .cardTitle))
                    .tracking(theme.typography.tracking(for: .cardTitle))
                    .foregroundStyle(theme.palette.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(presentation.authors)
                    .font(theme.typography.font(for: .caption))
                    .foregroundStyle(theme.palette.textMuted)
                    .lineLimit(1)
                Text("\(presentation.topic.uppercased()) · \(presentation.readTime)")
                    .font(theme.typography.font(for: .meta))
                    .tracking(theme.typography.tracking(for: .meta))
                    .foregroundStyle(theme.palette.textMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Read \(paper.title)")
    }

    /// Save or unsave icon button.
    private var saveButton: some View {
        ThemedIconButton(
            label: isSaved ? "Remove \(paper.title) from saved" : "Save \(paper.title)",
            systemImage: isSaved ? "bookmark.fill" : "bookmark",
            isActive: isSaved,
            action: onToggleSaved
        )
    }

    /// Rounded tile shape.
    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
