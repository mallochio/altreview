import AltReviewKit
import SwiftUI

/// Opens the discussion and shows the count when available.
struct PaperDiscussionLink: View {
    /// The paper whose forum will open.
    let paper: Paper
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// The discussion count after a successful read.
    @State private var count: Int?

    /// The navigation card.
    var body: some View {
        NavigationLink(value: ReadRoute.discussion(paper)) {
            HStack(spacing: 12) {
                Image(systemName: "bubble.left.and.bubble.right")
                    .foregroundStyle(theme.palette.accentText)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Discussion").font(theme.typography.headline).foregroundStyle(theme.palette.textPrimary)
                    Text(count.map { "\($0) replies" } ?? "Open threaded replies")
                        .font(theme.typography.footnote)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(theme.palette.textMuted)
                    .accessibilityHidden(true)
            }
            .padding(theme.layout.cardPadding)
            .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open discussion")
        .task(id: paper.id) {
            if let comments = try? await model.discussion(for: paper) {
                count = Self.countComments(comments)
            }
        }
    }

    /// Includes descendants in the count.
    private static func countComments(_ nodes: [CommentNode]) -> Int {
        nodes.reduce(0) { $0 + 1 + countComments($1.replies) }
    }
}
