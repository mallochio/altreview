import AltReviewKit
import Foundation

/// Display values derived from a Paper for themed cards and rows.
struct PaperPresentation {
    /// Topic or venue label.
    let topic: String
    /// Editorial gist or abstract fallback.
    let gist: String
    /// Reading time or venue fallback.
    let readTime: String
    /// Comma-separated author line.
    let authors: String
    /// Two-letter cover initials.
    let initials: String
    /// Cover fill index.
    let coverIndex: Int

    /// Derives display values from a paper.
    init(paper: Paper) {
        let editorial = paper.editorial
        let rawTopic = editorial?.topic ?? paper.primaryArea ?? paper.venue
        topic = rawTopic.isEmpty ? "Paper" : rawTopic
        gist = editorial?.gist ?? paper.abstract
        if let minutes = editorial?.readingMinutes {
            readTime = "\(minutes) min read"
        } else {
            readTime = paper.venue
        }
        authors = paper.authors.joined(separator: ", ")
        initials = Self.initials(from: paper.title)
        coverIndex = editorial?.coverIndex ?? 0
    }

    /// Builds two uppercase initials from the first two title words.
    private static func initials(from title: String) -> String {
        let letters = title
            .split(whereSeparator: { $0.isWhitespace || $0.isPunctuation })
            .prefix(2)
            .compactMap(\.first)
            .map { String($0).uppercased() }
            .joined()
        return letters.isEmpty ? "AR" : letters
    }
}
