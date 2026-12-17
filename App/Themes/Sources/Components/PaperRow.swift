import AltReviewKit
import SwiftUI

/// Paper list row adapted to Margin, Nocturne, and Tempo result cards.
public struct PaperRow: View {
    /// Paper displayed by the row.
    public let paper: Paper
    /// Optional one-based row index.
    public let index: Int?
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

    /// The themed row.
    public var body: some View {
        if theme == .tempo {
            tempoContainer
        } else {
            standardContainer
        }
    }

    /// Derived display values for the paper.
    private var presentation: PaperPresentation {
        PaperPresentation(paper: paper)
    }

    /// Formatted row index.
    private var indexText: String {
        index.map { String(format: "%02d", $0) } ?? "—"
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

    /// Main row button.
    private var openButton: some View {
        Button(action: onOpen) {
            rowContent
        }
        .buttonStyle(ThemeRowButtonStyle(
            tint: theme == .tempo ? .clear : theme.palette.accent.opacity(0.05),
            scale: reduceMotion ? 1 : (theme == .tempo ? 0.98 : 0.995),
            animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
        ))
        .accessibilityLabel("Read \(paper.title)")
    }

    /// Row layout for the active theme.
    @ViewBuilder
    private var rowContent: some View {
        switch theme {
        case .margin: marginRow
        case .nocturne: nocturneRow
        case .tempo: tempoRow
        }
    }

    /// Hairline-divided list container for Margin and Nocturne.
    private var standardContainer: some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                openButton
                saveButton
            }
            Divider().overlay(theme.palette.line)
        }
    }

    /// Individual result card for Tempo.
    private var tempoContainer: some View {
        HStack(spacing: 4) {
            openButton
            saveButton
        }
        .padding(10)
        .background(theme.palette.surface, in: cardShape)
        .overlay(cardShape.stroke(theme.palette.line, lineWidth: 1))
    }

    /// Shared title text.
    private var titleText: some View {
        Text(paper.title)
            .font(theme.typography.font(for: .cardTitle))
            .tracking(theme.typography.tracking(for: .cardTitle))
            .foregroundStyle(theme.palette.textPrimary)
            .multilineTextAlignment(.leading)
    }

    /// Shared author line.
    private var authorsText: some View {
        Text(presentation.authors)
            .font(theme.typography.font(for: .subheadline))
            .foregroundStyle(theme.palette.textMuted)
            .lineLimit(1)
    }

    /// Shared trailing arrow.
    private var arrowIcon: some View {
        Image(systemName: "arrow.up.right")
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(theme == .nocturne ? theme.palette.accent : theme.palette.textMuted)
            .accessibilityHidden(true)
    }

    /// Margin row with italic serif index.
    private var marginRow: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(indexText)
                .font(theme.typography.font(for: .index))
                .tracking(theme.typography.tracking(for: .index))
                .foregroundStyle(theme.palette.accentText)
                .frame(width: 28, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                titleText
                Text("\(presentation.topic.uppercased()) · \(presentation.readTime)")
                    .font(theme.typography.font(for: .meta))
                    .tracking(theme.typography.tracking(for: .meta))
                    .foregroundStyle(theme.palette.textMuted)
                authorsText
            }
            Spacer(minLength: 8)
            arrowIcon
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nocturne row with mono index and violet metadata dot.
    private var nocturneRow: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(indexText)
                .font(theme.typography.font(for: .index))
                .tracking(theme.typography.tracking(for: .index))
                .foregroundStyle(theme.palette.accent)
                .frame(width: 28, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                titleText
                nocturneMeta
                authorsText
            }
            Spacer(minLength: 8)
            arrowIcon
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nocturne topic and read time separated by a violet dot.
    private var nocturneMeta: some View {
        HStack(spacing: 6) {
            Text(presentation.topic.uppercased())
                .font(theme.typography.font(for: .meta))
                .tracking(theme.typography.tracking(for: .meta))
                .foregroundStyle(theme.palette.textMuted)
            Circle().fill(theme.palette.secondaryAccent).frame(width: 3, height: 3)
            Text(presentation.readTime.uppercased())
                .font(theme.typography.font(for: .meta))
                .tracking(theme.typography.tracking(for: .meta))
                .foregroundStyle(theme.palette.textMuted)
        }
    }

    /// Tempo result row with a small cover block.
    private var tempoRow: some View {
        HStack(spacing: 12) {
            ThemeCoverView(
                topic: presentation.topic,
                initials: presentation.initials,
                readTime: presentation.readTime,
                fillIndex: presentation.coverIndex
            )
            .frame(width: 52, height: 60)
            VStack(alignment: .leading, spacing: 4) {
                titleText
                Text(presentation.authors)
                    .font(theme.typography.font(for: .caption))
                    .foregroundStyle(theme.palette.textMuted)
                    .lineLimit(1)
                Text(presentation.topic.uppercased())
                    .font(theme.typography.font(for: .meta))
                    .tracking(theme.typography.tracking(for: .meta))
                    .foregroundStyle(theme.palette.textMuted)
            }
            Spacer(minLength: 4)
            arrowIcon
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Rounded row card shape.
    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
