import AltReviewKit
import Foundation
import SwiftUI

/// Safe plain-text abstract renderer with Margin drop cap and Nocturne numbering.
public struct AbstractSection: View {
    /// Paper whose abstract is rendered.
    public let paper: Paper
    /// Active theme from the environment.
    @Environment(\.theme) var theme

    /// The themed abstract.
    public var body: some View {
        switch theme {
        case .margin: marginBody
        case .nocturne: nocturneBody
        case .tempo: tempoBody
        }
    }

    /// Safe paragraph list from editorial data or the abstract.
    private var paragraphs: [String] {
        if let editorial = paper.editorial, !editorial.abstractParagraphs.isEmpty {
            return editorial.abstractParagraphs.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        }
        let parts = paper.abstract
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return parts.isEmpty ? [paper.abstract] : parts
    }

    /// Margin body with a serif drop cap on the first paragraph.
    private var marginBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let first = paragraphs.first {
                dropCapParagraph(first)
            }
            ForEach(Array(paragraphs.dropFirst().enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                    .font(theme.typography.font(for: .body))
                    .tracking(theme.typography.tracking(for: .body))
                    .lineSpacing(theme.typography.lineSpacing(for: .body))
                    .foregroundStyle(theme.palette.textPrimary)
                    .multilineTextAlignment(.leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// First Margin paragraph with an inline drop cap letter.
    private func dropCapParagraph(_ paragraph: String) -> some View {
        let firstLetter = paragraph.first.map(String.init) ?? ""
        let remainder = String(paragraph.dropFirst())
        let text = Text(firstLetter)
            .font(theme.typography.font(for: .dropCap))
            .foregroundStyle(theme.palette.accentText)
            + Text(remainder)
            .font(theme.typography.font(for: .body))
            .foregroundStyle(theme.palette.textPrimary)
        return text
            .tracking(theme.typography.tracking(for: .body))
            .lineSpacing(theme.typography.lineSpacing(for: .body))
            .multilineTextAlignment(.leading)
    }

    /// Nocturne numbered paragraphs.
    private var nocturneBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { index, paragraph in
                HStack(alignment: .top, spacing: 8) {
                    Text(String(format: "%02d", index + 1))
                        .font(theme.typography.font(for: .mono))
                        .tracking(theme.typography.tracking(for: .mono))
                        .foregroundStyle(theme.palette.accent)
                        .frame(width: 22, alignment: .leading)
                    Text(paragraph)
                        .font(theme.typography.font(for: .body))
                        .tracking(theme.typography.tracking(for: .body))
                        .lineSpacing(theme.typography.lineSpacing(for: .body))
                        .foregroundStyle(theme.palette.textSecondary)
                        .multilineTextAlignment(.leading)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Tempo warm body paragraphs.
    private var tempoBody: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                    .font(theme.typography.font(for: .body))
                    .tracking(theme.typography.tracking(for: .body))
                    .lineSpacing(theme.typography.lineSpacing(for: .body))
                    .foregroundStyle(theme.palette.textSecondary)
                    .multilineTextAlignment(.leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
