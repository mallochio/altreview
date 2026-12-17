import SwiftUI

/// Themed key-points list: Margin highlighter dots, Nocturne counters, Tempo card.
public struct KeyPointsCard: View {
    /// Key point texts.
    public let points: [String]
    /// Active theme from the environment.
    @Environment(\.theme) var theme

    /// The themed key points.
    public var body: some View {
        switch theme {
        case .margin: marginList
        case .nocturne: nocturneList
        case .tempo: tempoCard
        }
    }

    /// Margin list with highlighter dots and ink rings.
    private var marginList: some View {
        VStack(alignment: .leading, spacing: 10) {
            label
            ForEach(Array(points.enumerated()), id: \.offset) { _, point in
                HStack(alignment: .top, spacing: 10) {
                    Circle()
                        .fill(theme.palette.highlight)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(theme.palette.textPrimary, lineWidth: 1.5))
                        .padding(.top, 4)
                        .accessibilityHidden(true)
                    Text(point)
                        .font(theme.typography.font(for: .keyPoint))
                        .lineSpacing(theme.typography.lineSpacing(for: .keyPoint))
                        .foregroundStyle(theme.palette.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nocturne list with monospaced lime counters.
    private var nocturneList: some View {
        VStack(alignment: .leading, spacing: 12) {
            label
            ForEach(Array(points.enumerated()), id: \.offset) { index, point in
                HStack(alignment: .top, spacing: 10) {
                    Text(String(format: "%02d", index + 1))
                        .font(theme.typography.font(for: .mono))
                        .foregroundStyle(theme.palette.accent)
                        .frame(width: 24, alignment: .leading)
                    Text(point)
                        .font(theme.typography.font(for: .keyPoint))
                        .lineSpacing(theme.typography.lineSpacing(for: .keyPoint))
                        .foregroundStyle(theme.palette.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Tempo white card with colored dots.
    private var tempoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            label
            ForEach(Array(points.enumerated()), id: \.offset) { index, point in
                HStack(alignment: .top, spacing: 10) {
                    Circle()
                        .fill(dotColor(at: index))
                        .frame(width: 10, height: 10)
                        .padding(.top, 5)
                        .accessibilityHidden(true)
                    Text(point)
                        .font(theme.typography.font(for: .keyPoint))
                        .lineSpacing(theme.typography.lineSpacing(for: .keyPoint))
                        .foregroundStyle(theme.palette.textPrimary)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.surface, in: shape)
        .overlay(shape.stroke(theme.palette.line, lineWidth: 1))
    }

    /// Section label for the key points.
    private var label: some View {
        Text("KEY POINTS")
            .font(theme.typography.font(for: .gistLabel))
            .tracking(theme.typography.tracking(for: .gistLabel))
            .foregroundStyle(theme == .margin ? theme.palette.accentText : theme.palette.textMuted)
    }

    /// Dot color for Tempo key points.
    private func dotColor(at index: Int) -> Color {
        let colors = theme.palette.coverColors
        guard !colors.isEmpty else { return theme.palette.accent }
        return colors[index % colors.count]
    }

    /// Tempo card shape.
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
