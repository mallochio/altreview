import AltReviewKit
import SwiftUI

/// A themed gist or signal callout for a paper.
struct GistCardView: View {
    /// The gist text.
    let gist: String
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The card background for the active theme.
    private var background: Color {
        switch theme {
        case .margin: theme.palette.highlight
        case .nocturne: theme.palette.surfaceSecondary
        case .tempo: theme.palette.accentSoft
        }
    }

    /// The primary text color for the active theme.
    private var foreground: Color {
        switch theme {
        case .margin: theme.palette.highlightForeground
        case .nocturne, .tempo: theme.palette.textPrimary
        }
    }

    /// The label shown above the gist.
    private var label: String {
        switch theme {
        case .margin: "Gist"
        case .nocturne: "Signal"
        case .tempo: "Gist"
        }
    }

    /// Renders the gist card.
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                if theme == .nocturne {
                    Circle()
                        .fill(theme.palette.accent)
                        .frame(width: 8, height: 8)
                        .accessibilityHidden(true)
                }
                Text(label)
                    .font(theme.typography.gistLabel)
                    .foregroundStyle(theme.palette.accentText)
                    .textCase(.uppercase)
            }
            Text(SafeContent.plainText(gist))
                .font(theme.typography.callout)
                .foregroundStyle(foreground)
                .lineSpacing(theme.typography.lineSpacing(for: .callout))
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.layout.cardPadding)
        .background(background, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
        }
    }
}

/// Renders a paper abstract safely in the active theme's layout.
struct AbstractSectionView: View {
    /// The paper whose abstract is shown.
    let paper: Paper
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The sanitized abstract paragraphs.
    private var paragraphs: [String] {
        let source = paper.editorial?.abstractParagraphs ?? [paper.abstract]
        return source.map { SafeContent.plainText($0) }.filter { !$0.isEmpty }
    }

    /// Renders the abstract heading and paragraphs.
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Abstract")
                .font(theme.typography.title)
                .foregroundStyle(theme.palette.textPrimary)
            if paragraphs.isEmpty {
                Text("No abstract is available for this paper.")
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.palette.textMuted)
            } else {
                paragraphsView
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Renders paragraphs according to the active theme.
    @ViewBuilder
    private var paragraphsView: some View {
        switch theme {
        case .margin:
            marginParagraphs
        case .nocturne:
            nocturneParagraphs
        case .tempo:
            tempoParagraphs
        }
    }

    /// Renders Margin's drop-cap first paragraph and flowing body.
    private var marginParagraphs: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let first = paragraphs.first {
                let head = String(first.prefix(1))
                let tail = String(first.dropFirst())
                HStack(alignment: .top, spacing: 6) {
                    Text(head)
                        .font(theme.typography.dropCap)
                        .foregroundStyle(theme.palette.accentText)
                        .accessibilityHidden(true)
                    Text(tail)
                        .font(theme.typography.serifBody)
                        .foregroundStyle(theme.palette.textSecondary)
                        .lineSpacing(theme.typography.lineSpacing(for: .body))
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(first))
            }
            ForEach(Array(paragraphs.dropFirst().enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                    .font(theme.typography.serifBody)
                    .foregroundStyle(theme.palette.textSecondary)
                    .lineSpacing(theme.typography.lineSpacing(for: .body))
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
    }

    /// Renders Nocturne's numbered paragraph gutter.
    private var nocturneParagraphs: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { index, paragraph in
                HStack(alignment: .top, spacing: 10) {
                    Text(String(format: "%02d", index + 1))
                        .font(theme.typography.mono)
                        .foregroundStyle(theme.palette.accentText)
                        .accessibilityHidden(true)
                    Text(paragraph)
                        .font(theme.typography.serifBody)
                        .foregroundStyle(theme.palette.textSecondary)
                        .lineSpacing(theme.typography.lineSpacing(for: .body))
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
            }
        }
    }

    /// Renders Tempo's plain reading paragraphs.
    private var tempoParagraphs: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                    .font(theme.typography.serifBody)
                    .foregroundStyle(theme.palette.textSecondary)
                    .lineSpacing(theme.typography.lineSpacing(for: .body))
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
    }
}

/// A card listing a paper's key points.
struct AppKeyPointsCard: View {
    /// The key points to display.
    let points: [String]
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The sanitized non-empty key points.
    private var cleaned: [String] {
        points.map { SafeContent.plainText($0) }.filter { !$0.isEmpty }
    }

    /// The dot color for a key point index.
    private func dotColor(_ index: Int) -> Color {
        let colors = theme.palette.coverColors
        guard !colors.isEmpty else {
            return theme.palette.accent
        }
        return colors[index % colors.count]
    }

    /// Renders the key points card when points exist.
    var body: some View {
        if !cleaned.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Key points")
                    .font(theme.typography.title)
                    .foregroundStyle(theme.palette.textPrimary)
                ForEach(Array(cleaned.enumerated()), id: \.offset) { index, point in
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(dotColor(index))
                            .frame(width: 9, height: 9)
                            .padding(.top, 6)
                            .accessibilityHidden(true)
                        Text(point)
                            .font(theme.typography.keyPoint)
                            .foregroundStyle(theme.palette.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(theme.layout.cardPadding)
            .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                    .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
            }
        }
    }
}
