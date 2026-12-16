import Foundation

/// Helpers for immutable comment trees.
enum CommentTree {
    /// Returns whether a comment identifier exists in the tree.
    static func contains(id: String, in nodes: [CommentNode]) -> Bool {
        for node in nodes {
            if node.id == id || contains(id: id, in: node.replies) {
                return true
            }
        }
        return false
    }

    /// Inserts a reply under its parent or at the top level when no parent is found.
    static func inserting(_ reply: CommentNode, into nodes: [CommentNode]) -> [CommentNode] {
        guard let parentID = reply.parentID else {
            return nodes + [reply]
        }
        let result = insert(reply, parentID: parentID, into: nodes)
        return result.inserted ? result.nodes : nodes + [reply]
    }

    /// Inserts a reply under a parent identifier without top-level fallback.
    private static func insert(
        _ reply: CommentNode,
        parentID: String,
        into nodes: [CommentNode]
    ) -> (nodes: [CommentNode], inserted: Bool) {
        var changed = false
        let updated = nodes.map { node -> CommentNode in
            if node.id == parentID {
                changed = true
                return node.withReplies(node.replies + [reply])
            }
            let nested = insert(reply, parentID: parentID, into: node.replies)
            if nested.inserted {
                changed = true
                return node.withReplies(nested.nodes)
            }
            return node
        }
        return (updated, changed)
    }
}

extension CommentNode {
    /// Returns a copy with replaced replies.
    func withReplies(_ replies: [CommentNode]) -> CommentNode {
        CommentNode(
            id: id,
            forumID: forumID,
            parentID: parentID,
            author: author,
            body: body,
            createdAt: createdAt,
            isAuthorDeleted: isAuthorDeleted,
            replies: replies,
            isMock: isMock
        )
    }
}
