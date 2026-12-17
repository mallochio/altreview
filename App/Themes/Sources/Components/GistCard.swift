import SwiftUI

/// Themed gist panel: Margin highlighter, Nocturne signal, Tempo lilac.
public struct GistCard: View {
    /// Gist text.
    public let text: String
    /// Active theme from the environment.
    @Environment(\.theme) var theme

    /// The themed gist card.
    public var body: some View {
        Group {
            switch theme {
            case .margin: marginCard
            case .nocturne: nocturneCard
            case .tempo: tempoCard
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Gist: \(text)")
    }

    /// Margin white card with highlighter text.
    private var marginCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("GIST")
                .font(theme.typography.font(for: .gistLabel))
                .tracking(theme.typography.tracking(for: .gistLabel))
                .foregroundStyle(theme.palette.accentText)
            HighlightedText(
                text: text,
                font: theme.typography.font(for: .callout),
                tracking: theme.typography.tracking(for: .callout),
                lineSpacing: theme.typography.lineSpacing(for: .callout),
                background: theme.palette.highlight,
                foreground: theme.palette.textPrimary
            )
            .multilineTextAlignment(.leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.surface, in: shape)
        .overlay(shape.stroke(theme.palette.line, lineWidth: 1))
    }

    /// Nocturne lime-tinted signal block.
    private var nocturneCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("GIST")
                .font(theme.typography.font(for: .gistLabel))
                .tracking(theme.typography.tracking(for: .gistLabel))
                .foregroundStyle(theme.palette.accent)
            Text(text)
                .font(theme.typography.font(for: .callout))
                .tracking(theme.typography.tracking(for: .callout))
                .lineSpacing(theme.typography.lineSpacing(for: .callout))
                .foregroundStyle(theme.palette.textPrimary)
                .multilineTextAlignment(.leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.accentSoft, in: shape)
        .overlay(shape.stroke(theme.palette.accent.opacity(0.32), lineWidth: 1))
    }

    /// Tempo lilac panel with yellow label pill.
    private var tempoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("GIST")
                .font(theme.typography.font(for: .gistLabel))
                .tracking(theme.typography.tracking(for: .gistLabel))
                .foregroundStyle(theme.palette.highlightForeground)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(theme.palette.highlight, in: Capsule())
            Text(text)
                .font(theme.typography.font(for: .callout))
                .tracking(theme.typography.tracking(for: .callout))
                .lineSpacing(theme.typography.lineSpacing(for: .callout))
                .foregroundStyle(theme.palette.textPrimary)
                .multilineTextAlignment(.leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.secondaryAccent, in: shape)
    }

    /// Rounded card shape.
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
