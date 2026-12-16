import AltReviewKit
import SwiftUI

/// Identifies the comment being replied to.
struct ComposerTarget: Identifiable {
    /// The parent comment identifier, or nil for a top-level reply.
    let parentID: String?
    /// The parent author display name, if any.
    let author: String?

    /// Stable identity for sheet presentation.
    var id: String {
        parentID ?? "root"
    }
}

/// The threaded discussion screen for a paper.
struct DiscussionView: View {
    /// The paper whose discussion is shown.
    let paper: Paper
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// The loaded top-level comments.
    @State private var comments: [CommentNode] = []
    /// Whether comments are loading.
    @State private var isLoading = true
    /// A loading error message.
    @State private var errorMessage: String?
    /// The reply target sheet item.
    @State private var composerTarget: ComposerTarget?

    /// The total number of comments including nested replies.
    private var totalCount: Int {
        Self.count(comments)
    }

    /// The discussion content.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.layout.sectionSpacing) {
                header
                content
            }
            .padding(.horizontal, theme.layout.contentInset)
            .padding(.top, 8)
            .padding(.bottom, 120)
        }
        .background(theme.palette.background)
        .navigationTitle("Discussion")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            replyBar
        }
        .sheet(item: $composerTarget) { target in
            ReplyComposerView(
                paper: paper,
                parentID: target.parentID,
                parentAuthor: target.author
            ) {
                Task {
                    await load()
                }
            }
            .environment(model)
            .theme(theme)
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .task {
            await load()
        }
    }

    /// The paper context and discussion heading.
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            AppModeBadge(mode: model.mode, compact: true)
            Text(SafeContent.plainText(paper.title))
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Text("Discussion")
                .font(theme.typography.display)
                .foregroundStyle(theme.palette.textPrimary)
                .accessibilityAddTraits(.isHeader)
            if !isLoading, errorMessage == nil {
                Text(totalCount == 1 ? "1 reply" : "\(totalCount) replies")
                    .font(theme.typography.meta)
                    .foregroundStyle(theme.palette.textMuted)
            }
        }
    }

    /// Renders loading, error, empty, or threaded comment states.
    @ViewBuilder
    private var content: some View {
        if isLoading {
            LoadingStateView(label: "Loading discussion")
        } else if let errorMessage {
            ErrorStateView(
                title: "Couldn't load discussion",
                message: errorMessage
            ) {
                Task {
                    await load()
                }
            }
        } else if comments.isEmpty {
            EmptyStateView(
                title: "No replies yet",
                message: "Be the first to add a reply. Sample mode creates a local mock reply only."
            )
        } else {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(comments) { node in
                    CommentRowView(node: node, depth: 0) { parentID, author in
                        composerTarget = ComposerTarget(parentID: parentID, author: author)
                    }
                }
            }
        }
    }

    /// The bottom reply action bar.
    private var replyBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(theme.palette.line)
                .frame(height: 1)
            AppButton(title: "Write a reply", systemImage: "square.and.pencil") {
                composerTarget = ComposerTarget(parentID: nil, author: nil)
            }
            .padding(.horizontal, theme.layout.contentInset)
            .padding(.vertical, 10)
        }
        .background(theme.palette.navBackground)
    }

    /// Loads the discussion from the active service.
    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let page = try await model.discussion(for: paper)
            comments = page.items
            isLoading = false
        } catch {
            errorMessage = model.message(for: error)
            isLoading = false
        }
    }

    /// Counts comments recursively.
    private static func count(_ nodes: [CommentNode]) -> Int {
        nodes.reduce(0) { total, node in
            total + 1 + count(node.replies)
        }
    }
}
