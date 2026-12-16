import AltReviewKit
import SwiftUI

/// Tempo yellow cover story card with ink CTA and geometric art.
struct TempoCoverStoryCard: View {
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

    /// The Tempo card.
    var body: some View {
        ZStack(alignment: .topTrailing) {
            decorativeArt
            VStack(alignment: .leading, spacing: 12) {
                header
                openButton
            }
            .padding(theme.layout.cardPadding)
        }
        .background(theme.palette.highlight, in: cardShape)
        .clipShape(cardShape)
        .overlay(cardShape.stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth))
    }

    /// Derived display values for the paper.
    private var presentation: PaperPresentation {
        PaperPresentation(paper: paper)
    }

    /// Coral circle and rotated lilac square art.
    private var decorativeArt: some View {
        ZStack {
            Circle()
                .fill(theme.palette.accent)
                .frame(width: 58, height: 58)
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(theme.palette.secondaryAccent)
                .frame(width: 44, height: 44)
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(theme.palette.textPrimary, lineWidth: 2)
                )
                .rotationEffect(.degrees(-12))
        }
        .offset(x: 18, y: -18)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    /// Top row with ink topic pill, read time, and save button.
    private var header: some View {
        HStack(spacing: 8) {
            Text(presentation.topic.uppercased())
                .font(theme.typography.font(for: .meta))
                .tracking(theme.typography.tracking(for: .meta))
                .foregroundStyle(theme.palette.background)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(theme.palette.textPrimary, in: Capsule())
            Spacer(minLength: 4)
            Text(presentation.readTime)
                .font(theme.typography.font(for: .meta))
                .tracking(theme.typography.tracking(for: .meta))
                .foregroundStyle(theme.palette.textPrimary.opacity(0.75))
            ThemedIconButton(
                label: isSaved ? "Remove saved paper" : "Save paper",
                systemImage: isSaved ? "bookmark.fill" : "bookmark",
                isActive: isSaved,
                action: onToggleSaved
            )
        }
    }

    /// Main open button with title, gist, and ink pill CTA.
    private var openButton: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 10) {
                Text(paper.title)
                    .font(theme.typography.font(for: .heroTitle))
                    .tracking(theme.typography.tracking(for: .heroTitle))
                    .foregroundStyle(theme.palette.textPrimary)
                    .multilineTextAlignment(.leading)
                    .padding(.trailing, 40)
                Text(presentation.gist)
                    .font(theme.typography.font(for: .callout))
                    .tracking(theme.typography.tracking(for: .callout))
                    .lineSpacing(theme.typography.lineSpacing(for: .callout))
                    .foregroundStyle(theme.palette.textPrimary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                ctaPill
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

    /// Ink capsule CTA with arrow.
    private var ctaPill: some View {
        HStack(spacing: 6) {
            Text("Read paper")
                .font(theme.typography.font(for: .button))
                .tracking(theme.typography.tracking(for: .button))
            Image(systemName: "arrow.right").accessibilityHidden(true)
        }
        .foregroundStyle(theme.palette.background)
        .padding(.horizontal, 16)
        .frame(minHeight: 46)
        .background(theme.palette.textPrimary, in: Capsule())
    }

    /// Rounded card shape.
    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
