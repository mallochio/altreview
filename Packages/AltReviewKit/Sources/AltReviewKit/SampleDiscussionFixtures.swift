import Foundation

/// Synthetic discussions and reply audiences.
enum SampleDiscussionFixtures {
    /// Builds deterministic threaded comments for a paper.
    static func discussion(for paper: Paper) -> [CommentNode] {
        let base = paper.publishedDate ?? SampleDates.utc(2026, 1, 1)
        let topID = "\(paper.id)-comment-1"
        let replyID = "\(topID)-reply-1"
        let deepID = "\(replyID)-reply-1"
        let secondID = "\(paper.id)-comment-2"
        let first = CommentNode(
            id: topID,
            forumID: paper.id,
            author: "Rowan Pike",
            body: "**Synthetic sample comment.** The summary makes the main trade-off easy to see. I would like to compare the evidence with a second reading.",
            createdAt: base.addingTimeInterval(3600),
            replies: [
                CommentNode(
                    id: replyID,
                    forumID: paper.id,
                    parentID: topID,
                    author: "Sage Elm",
                    body: "That comparison is useful. The sample discussion keeps the reply readable and avoids presenting any claim as a real result.",
                    createdAt: base.addingTimeInterval(5400),
                    replies: [
                        CommentNode(
                            id: deepID,
                            forumID: paper.id,
                            parentID: replyID,
                            author: "Lin Harbor",
                            body: "Agreed. A short evidence table would make the thread even easier to follow.",
                            createdAt: base.addingTimeInterval(7200)
                        ),
                    ]
                ),
            ]
        )
        let second = CommentNode(
            id: secondID,
            forumID: paper.id,
            author: "Nova Reed",
            body: "This is a synthetic second top-level comment for exercising threaded display and deleted-author handling.",
            createdAt: base.addingTimeInterval(9000),
            isAuthorDeleted: paper.id == "quiet-cost-always-on-assistants"
        )
        return [first, second]
    }

    /// Returns the sample reply audiences for a known forum.
    static func replyAudiences(for forumID: String) -> [WriteAudience] {
        guard SamplePaperFixtures.papers.contains(where: { $0.id == forumID }) else {
            return []
        }
        return [
            WriteAudience(
                identifier: "readers:everyone",
                displayName: "Everyone",
                detail: "Visible to anyone who can read this paper's forum."
            ),
            WriteAudience(
                identifier: "readers:paperReaders",
                displayName: "Paper readers",
                detail: "Visible only to readers of this paper, including authors and reviewers."
            ),
        ]
    }
}
