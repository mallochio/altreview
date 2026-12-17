import AltReviewKit
import SwiftUI

/// Renders one comment node with nested replies and collapse control.
struct CommentRowView: View {
    /// The comment to display.
    let node: CommentNode
    /// The nesting depth of this comment.
    let depth: Int
    /// Opens the composer for this comment.
    let onReply: (String, String) -> Void
    /// The active theme.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Whether nested replies are collapsed.
    @State private var isCollapsed = false

    /// The author label shown for the comment.
    private var authorLabel: String {
        node.isAuthorDeleted ? "Deleted author" : SafeContent.plainText(node.author)
    }

    /// The indentation applied to nested replies.
    private var replyIndent: CGFloat {
        CGFloat(min(depth + 1, 4)) * 12
    }

    /// Renders the comment card and its replies.
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            headerRow
            SafeMarkdownText(
                text: node.body,
                font: theme.typography.body,
                color: theme.palette.textSecondary
            )
            replyButton
            if !isCollapsed, !node.replies.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(node.replies) { reply in
                        CommentRowView(node: reply, depth: depth + 1, onReply: onReply)
                    }
                }
                .padding(.leading, replyIndent)
            }
        }
        .padding(theme.layout.cardPadding)
        .background(
            theme.palette.surface,
            in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
        }
        .accessibilityElement(children: .contain)
    }

    /// The author, timestamp, mock badge, and collapse control.
    private var headerRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(authorLabel)
                .font(theme.typography.subheadline.weight(.semibold))
                .foregroundStyle(theme.palette.textPrimary)
            Text(node.createdAt.formatted(date: .abbreviated, time: .shortened))
                .font(theme.typography.caption)
                .foregroundStyle(theme.palette.textMuted)
            if node.isMock {
                Text("Mock · not posted")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.highlightForeground)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(theme.palette.highlight, in: Capsule())
            }
            Spacer(minLength: 0)
            if !node.replies.isEmpty {
                Button {
                    withAnimation(theme.motion.tabAnimation(reduceMotion: reduceMotion)) {
                        isCollapsed.toggle()
                    }
                } label: {
                    Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                        .font(theme.typography.caption.weight(.bold))
                        .foregroundStyle(theme.palette.textSecondary)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(isCollapsed ? "Expand replies" : "Collapse replies"))
                .accessibilityValue(Text("\(node.replies.count) replies"))
            }
        }
    }

    /// The reply action for this comment.
    private var replyButton: some View {
        Button {
            onReply(node.id, authorLabel)
        } label: {
            Label("Reply", systemImage: "arrowshape.turn.up.left")
                .font(theme.typography.footnote.weight(.semibold))
                .foregroundStyle(theme.palette.accentText)
                .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Reply to \(authorLabel)"))
    }
}
