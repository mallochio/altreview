import AltReviewKit
import SwiftUI

/// Margin editorial cover story card with highlighter gist.
struct MarginCoverStoryCard: View {
    /// Paper displayed by the card.
    let paper: Paper
    /// Whether the paper is saved locally.
    let isSaved: Bool
    /// Action to open the paper.
    let onOpen: () -> Void
    /// Action to toggle the saved state.
    let onToggleSaved: () -> Void
    /// Active theme from the environment.
    @Environment(\.theme) var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    /// The Margin card.
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            openButton
        }
        .padding(theme.layout.cardPadding)
        .background(theme.palette.surface, in: cardShape)
        .overlay(cardShape.stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth))
        .shadow(color: theme.layout.cardShadowColor, radius: theme.layout.cardShadowRadius, y: theme.layout.cardShadowY)
    }

    /// Derived display values for the paper.
    private var presentation: PaperPresentation {
        PaperPresentation(paper: paper)
    }

    /// Top metadata row with save button.
    private var header: some View {
        HStack(spacing: 8) {
            Text(presentation.topic.uppercased())
                .font(theme.typography.font(for: .meta))
                .tracking(theme.typography.tracking(for: .meta))
                .foregroundStyle(theme.palette.accentText)
            Spacer(minLength: 4)
            Text(presentation.readTime)
                .font(theme.typography.font(for: .meta))
                .tracking(theme.typography.tracking(for: .meta))
                .foregroundStyle(theme.palette.textMuted)
            ThemedIconButton(
                label: isSaved ? "Remove saved paper" : "Save paper",
                systemImage: isSaved ? "bookmark.fill" : "bookmark",
                isActive: isSaved,
                action: onToggleSaved
            )
        }
    }

    /// Main open button with title, gist, and CTA.
    private var openButton: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 10) {
                Text(paper.title)
                    .font(theme.typography.font(for: .heroTitle))
                    .tracking(theme.typography.tracking(for: .heroTitle))
                    .foregroundStyle(theme.palette.textPrimary)
                    .multilineTextAlignment(.leading)
                gist
                ctaRow
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(ThemePressButtonStyle(
            scale: reduceMotion ? 1 : 0.985,
            animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
        ))
        .accessibilityLabel("Read \(paper.title)")
    }

    /// Highlighter gist text.
    private var gist: some View {
        HighlightedText(
            text: presentation.gist,
            font: theme.typography.font(for: .callout),
            tracking: theme.typography.tracking(for: .callout),
            lineSpacing: theme.typography.lineSpacing(for: .callout),
            background: theme.palette.highlight,
            foreground: theme.palette.textPrimary
        )
        .lineLimit(3)
        .multilineTextAlignment(.leading)
    }

    /// Text call to action with arrow.
    private var ctaRow: some View {
        HStack(spacing: 6) {
            Text("Read paper")
                .font(theme.typography.font(for: .button))
                .tracking(theme.typography.tracking(for: .button))
            Image(systemName: "arrow.right").accessibilityHidden(true)
        }
        .foregroundStyle(theme.palette.accentText)
    }

    /// Rounded card shape.
    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
