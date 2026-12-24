import Foundation

/// A threaded discussion comment.
public struct CommentNode: Identifiable, Hashable, Codable, Sendable {
    /// The comment identifier.
    public let id: String
    /// The forum identifier.
    public let forumID: String
    /// The parent comment identifier, or nil for a top-level comment.
    public let parentID: String?
    /// The author display name.
    public let author: String
    /// The plain text or safe Markdown body.
    public let body: String
    /// The creation date.
    public let createdAt: Date
    /// Whether the author was deleted.
    public let isAuthorDeleted: Bool
    /// The nested replies.
    public let replies: [CommentNode]
    /// Whether the comment is a sample-mode mock reply.
    public let isMock: Bool

    /// Creates a comment node.
    public init(
        id: String,
        forumID: String,
        parentID: String? = nil,
        author: String,
        body: String,
        createdAt: Date,
        isAuthorDeleted: Bool = false,
        replies: [CommentNode] = [],
        isMock: Bool = false
    ) {
        self.id = id
        self.forumID = forumID
        self.parentID = parentID
        self.author = author
        self.body = body
        self.createdAt = createdAt
        self.isAuthorDeleted = isAuthorDeleted
        self.replies = replies
        self.isMock = isMock
    }

    /// Counts the given comments and all of their nested replies.
    public static func count(in nodes: [CommentNode]) -> Int {
        nodes.reduce(0) { $0 + 1 + count(in: $1.replies) }
    }
}
