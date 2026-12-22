import AltReviewKit
import SwiftUI

/// A cover story card for the first feed paper.
struct AppCoverStoryCard: View {
    /// The featured paper.
    let paper: Paper
    /// Whether the paper is saved.
    let isSaved: Bool
    /// Opens the paper.
    let onOpen: () -> Void
    /// Toggles the saved state.
    let onToggleSaved: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The display topic label.
    private var topic: String {
        paper.editorial?.topic ?? paper.keywords.first ?? "Paper"
    }

    /// The display reading time.
    private var readingMinutes: Int {
        AppPaperPresentation.readingMinutes(for: paper)
    }

    /// Renders the cover story.
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Cover story · \(topic)")
                    .font(theme.typography.meta)
                    .foregroundStyle(theme.palette.accentText)
                    .textCase(.uppercase)
                Spacer()
                AppIconButton(
                    systemImage: isSaved ? "bookmark.fill" : "bookmark",
                    accessibilityLabel: isSaved ? "Remove from saved" : "Save for later",
                    isActive: isSaved,
                    action: onToggleSaved
                )
            }
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(SafeContent.plainText(paper.title))
                        .font(theme.typography.largeTitle)
                        .foregroundStyle(theme.palette.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(AppPaperPresentation.authors(paper))
                        .font(theme.typography.subheadline)
                        .foregroundStyle(theme.palette.textSecondary)
                    if let gist = paper.editorial?.gist {
                        Text(SafeContent.plainText(gist))
                            .font(theme.typography.callout)
                            .foregroundStyle(theme.palette.textPrimary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(AppPaperPresentation.metaLine(for: paper, minutes: readingMinutes))
                        .font(theme.typography.meta)
                        .foregroundStyle(theme.palette.textMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Open \(SafeContent.plainText(paper.title))"))
        }
        .padding(theme.layout.cardPadding)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
        }
        .shadow(
            color: theme.layout.cardShadowColor,
            radius: theme.layout.cardShadowRadius,
            y: theme.layout.cardShadowY
        )
    }
}

/// A numbered paper row used by the Margin and Nocturne feeds.
struct PaperRowCard: View {
    /// The paper to show.
    let paper: Paper
    /// The optional row number.
    let index: Int?
    /// Whether the paper is saved.
    let isSaved: Bool
    /// Opens the paper.
    let onOpen: () -> Void
    /// Toggles the saved state.
    let onToggleSaved: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the paper row.
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            if let index {
                Text(String(format: "%02d", index))
                    .font(theme.typography.index)
                    .foregroundStyle(theme.palette.accentText)
                    .accessibilityHidden(true)
            }
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(SafeContent.plainText(paper.title))
                        .font(theme.typography.rowTitle)
                        .foregroundStyle(theme.palette.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(AppPaperPresentation.authors(paper))
                        .font(theme.typography.subheadline)
                        .foregroundStyle(theme.palette.textSecondary)
                        .multilineTextAlignment(.leading)
                    Text(AppPaperPresentation.metaLine(for: paper, minutes: AppPaperPresentation.readingMinutes(for: paper)))
                        .font(theme.typography.meta)
                        .foregroundStyle(theme.palette.textMuted)
                    if let gist = paper.editorial?.gist {
                        Text(SafeContent.plainText(gist))
                            .font(theme.typography.footnote)
                            .foregroundStyle(theme.palette.textSecondary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Open \(SafeContent.plainText(paper.title))"))
            AppIconButton(
                systemImage: isSaved ? "bookmark.fill" : "bookmark",
                accessibilityLabel: isSaved ? "Remove from saved" : "Save for later",
                isActive: isSaved,
                action: onToggleSaved
            )
        }
        .padding(theme.layout.cardPadding)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
        }
    }
}

/// A color-blocked shelf tile used by the Tempo feed grid.
struct AppPaperShelfTile: View {
    /// The paper to show.
    let paper: Paper
    /// Whether the paper is saved.
    let isSaved: Bool
    /// Opens the paper.
    let onOpen: () -> Void
    /// Toggles the saved state.
    let onToggleSaved: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The cover fill color.
    private var coverColor: Color {
        let colors = theme.palette.coverColors
        guard !colors.isEmpty else {
            return theme.palette.accentSoft
        }
        let index = (paper.editorial?.coverIndex ?? 0) % colors.count
        return colors[index]
    }

    /// Renders the shelf tile.
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(AppPaperPresentation.coverCode(for: paper))
                            .font(theme.typography.coverInitials)
                            .foregroundStyle(Color(hex: 0x201C15))
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        Text(AppPaperPresentation.coverMeta(for: paper))
                            .font(theme.typography.caption)
                            .foregroundStyle(Color(hex: 0x201C15).opacity(0.8))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
                    .padding(10)
                    .background(coverColor, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
                    Text(SafeContent.plainText(paper.title))
                        .font(theme.typography.rowTitle)
                        .foregroundStyle(theme.palette.textPrimary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(AppPaperPresentation.authors(paper))
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.palette.textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Open \(SafeContent.plainText(paper.title))"))
            HStack {
                Text(AppPaperPresentation.metaLine(for: paper, minutes: AppPaperPresentation.readingMinutes(for: paper)))
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.textMuted)
                    .lineLimit(1)
                Spacer(minLength: 0)
                AppIconButton(
                    systemImage: isSaved ? "bookmark.fill" : "bookmark",
                    accessibilityLabel: isSaved ? "Remove from saved" : "Save for later",
                    isActive: isSaved,
                    action: onToggleSaved
                )
            }
        }
        .padding(10)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
        }
    }
}

/// Shared presentation helpers for paper values.
enum AppPaperPresentation {
    /// Formats the author list for display.
    static func authors(_ paper: Paper) -> String {
        SafeContent.plainText(paper.authors.joined(separator: ", "))
    }

    /// Returns the reading minutes from editorial data or a word-count estimate.
    static func readingMinutes(for paper: Paper) -> Int {
        if let minutes = paper.editorial?.readingMinutes, minutes > 0 {
            return minutes
        }
        let words = paper.abstract.split(whereSeparator: \.isWhitespace).count
        return max(1, Int((Double(words) / 200).rounded(.up)))
    }

    /// Builds the metadata line for a paper.
    static func metaLine(for paper: Paper, minutes: Int) -> String {
        let venue = SafeContent.plainText(paper.venue)
        let read = "\(minutes) min read"
        return venue.isEmpty ? read : "\(venue) · \(read)"
    }

    /// Returns a short cover code for a shelf tile.
    static func coverCode(for paper: Paper) -> String {
        let words = paper.title.split(whereSeparator: \.isWhitespace)
        let initials = words.prefix(2).compactMap(\.first).map(String.init).joined()
        return initials.uppercased()
    }

    /// Returns compact cover metadata for a shelf tile.
    static func coverMeta(for paper: Paper) -> String {
        let topic = paper.editorial?.topic ?? paper.keywords.first ?? "Paper"
        return "\(topic) · \(readingMinutes(for: paper)) min"
    }
}
