import AltReviewKit
import SwiftUI

/// Nocturne signal card with lime gist block and decorative ring.
struct NocturneCoverStoryCard: View {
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

    /// The Nocturne card.
    var body: some View {
        ZStack(alignment: .topTrailing) {
            decorativeRing
            VStack(alignment: .leading, spacing: 12) {
                header
                openButton
            }
            .padding(theme.layout.cardPadding)
        }
        .background(
            LinearGradient(
                colors: [theme.palette.surfaceSecondary, theme.palette.surface],
                startPoint: .top,
                endPoint: .bottom
            ),
            in: cardShape
        )
        .clipShape(cardShape)
        .overlay(cardShape.stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth))
    }

    /// Derived display values for the paper.
    private var presentation: PaperPresentation {
        PaperPresentation(paper: paper)
    }

    /// Decorative lime circle bleeding off the card corner.
    private var decorativeRing: some View {
        Circle()
            .stroke(theme.palette.accent.opacity(0.18), lineWidth: 1)
            .frame(width: 168, height: 168)
            .offset(x: 72, y: -88)
            .accessibilityHidden(true)
            .allowsHitTesting(false)
    }

    /// Top metadata row with lime dot and save button.
    private var header: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(theme.palette.accent)
                .frame(width: 6, height: 6)
                .overlay(Circle().stroke(theme.palette.accent.opacity(0.12), lineWidth: 4))
                .accessibilityHidden(true)
            Text(presentation.topic.uppercased())
                .font(theme.typography.font(for: .meta))
                .tracking(theme.typography.tracking(for: .meta))
                .foregroundStyle(theme.palette.textMuted)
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

    /// Main open button with title, gist block, and CTA.
    private var openButton: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 12) {
                Text(paper.title)
                    .font(theme.typography.font(for: .heroTitle))
                    .tracking(theme.typography.tracking(for: .heroTitle))
                    .foregroundStyle(theme.palette.textPrimary)
                    .multilineTextAlignment(.leading)
                gistBlock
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

    /// Hairline-separated lime gist block.
    private var gistBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Divider().overlay(theme.palette.line)
            Text("GIST")
                .font(theme.typography.font(for: .gistLabel))
                .tracking(theme.typography.tracking(for: .gistLabel))
                .foregroundStyle(theme.palette.accent)
            Text(presentation.gist)
                .font(theme.typography.font(for: .callout))
                .tracking(theme.typography.tracking(for: .callout))
                .lineSpacing(theme.typography.lineSpacing(for: .callout))
                .foregroundStyle(theme.palette.textPrimary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
        }
    }

    /// Lime text call to action with diagonal arrow.
    private var ctaRow: some View {
        HStack(spacing: 6) {
            Text("Read paper")
                .font(theme.typography.font(for: .button))
                .tracking(theme.typography.tracking(for: .button))
            Image(systemName: "arrow.up.right").accessibilityHidden(true)
        }
        .foregroundStyle(theme.palette.accent)
    }

    /// Rounded card shape.
    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
