import Foundation
import OpenReviewAPI

/// Maps internal notes and generated groups to public models.
enum LiveMapping {
    /// Maps a note to a paper when readable.
    static func paper(from note: OpenReviewNote, viewer: ViewerIdentity) -> Paper? {
        guard let redacted = note.redacted(by: viewer) else {
            return nil
        }
        let title = redacted.content.title ?? ""
        return Paper(
            id: redacted.id,
            forumID: redacted.forum,
            title: title,
            authors: redacted.content.authors,
            abstract: redacted.content.abstract ?? "",
            venue: redacted.content.venue ?? "",
            venueID: redacted.content.venueID,
            keywords: redacted.content.keywords,
            primaryArea: redacted.content.primaryArea,
            submissionNumber: redacted.number,
            publishedDate: redacted.publishedAt,
            pdfAvailable: !(redacted.content.pdf ?? "").isEmpty,
            readers: redacted.readers,
            nonreaders: redacted.nonreaders,
            editorial: nil,
            replyCount: redacted.replyCount
        )
    }

    /// Maps a note to a comment when readable.
    static func comment(
        from note: OpenReviewNote,
        forumID: String,
        viewer: ViewerIdentity
    ) -> CommentNode? {
        guard let redacted = note.redacted(by: viewer) else {
            return nil
        }
        let parent = redacted.replyto == forumID ? nil : redacted.replyto
        return CommentNode(
            id: redacted.id,
            forumID: forumID,
            parentID: parent,
            author: authorDisplay(from: redacted.signatures),
            body: bodyText(from: redacted.content),
            createdAt: redacted.createdAt ?? Date(timeIntervalSince1970: 0),
            isAuthorDeleted: redacted.signatures.isEmpty,
            replies: [],
            isMock: false
        )
    }

    /// Builds a threaded tree from flat comments.
    ///
    /// Comments whose parent chain loops back on itself are never reached
    /// from a top-level comment. Each loop is surfaced as an extra
    /// top-level thread, started at its oldest comment and placed after
    /// the regular threads, instead of being dropped.
    static func buildTree(from comments: [CommentNode]) -> [CommentNode] {
        let sorted = comments.sorted(by: compareComments)
        let ids = Set(sorted.map(\.id))
        var byParent: [String: [CommentNode]] = [:]
        var roots: [CommentNode] = []
        for comment in sorted {
            if let parent = comment.parentID, ids.contains(parent) {
                byParent[parent, default: []].append(comment)
            } else {
                roots.append(comment)
            }
        }
        var attached = 0
        var tree = roots.map { attach($0, children: byParent, count: &attached) }
        if attached != sorted.count || ids.count != sorted.count {
            appendLoops(to: &tree, from: sorted, children: byParent)
        }
        return tree
    }

    /// Maps a venue group to a public venue.
    static func venue(
        from group: Components.Schemas.Group,
        deadline: Date?
    ) -> Venue? {
        guard let id = group.id, !id.isEmpty else {
            return nil
        }
        let content = NoteContent.from(group.content)
        let name = content.value("title")?.stringValue
            ?? content.value("official_venue_name")?.stringValue
            ?? id
        let shortName = content.value("subtitle")?.stringValue
        let description = group.description
            ?? content.value("instructions")?.stringValue
        let submissionID = content.value("submission_id")?.stringValue
        let submissionVenueID = content.value("submission_venue_id")?.stringValue
        return Venue(
            id: id,
            name: name,
            shortName: shortName,
            groupID: id,
            description: description,
            submissionDeadline: deadline,
            acceptsSubmissions: submissionID != nil && submissionVenueID != nil
        )
    }

    /// Sorts comments deterministically.
    private static func compareComments(_ lhs: CommentNode, _ rhs: CommentNode) -> Bool {
        if lhs.createdAt == rhs.createdAt {
            return lhs.id < rhs.id
        }
        return lhs.createdAt < rhs.createdAt
    }

    /// Attaches nested children to one comment without recursing, so deep
    /// reply chains cost linear time and stack space.
    ///
    /// A child whose identifier is already on the path from `root` is
    /// skipped, which stops loops in the parent chain. A child without
    /// replies cannot close a loop, so it is attached directly. Adds one to
    /// `count` for every attached comment.
    private static func attach(
        _ root: CommentNode,
        children: [String: [CommentNode]],
        count: inout Int
    ) -> CommentNode {
        count += 1
        guard let replies = children[root.id] else {
            return root
        }
        var stack = [TreeFrame(node: root, children: replies)]
        var path: Set<String> = [root.id]
        while true {
            let top = stack.count - 1
            if let child = stack[top].nextChild() {
                guard let replies = children[child.id] else {
                    count += 1
                    stack[top].built.append(child)
                    continue
                }
                if path.insert(child.id).inserted {
                    count += 1
                    stack.append(TreeFrame(node: child, children: replies))
                }
                continue
            }
            let frame = stack.removeLast()
            path.remove(frame.node.id)
            let built = frame.node.withReplies(frame.built)
            guard top > 0 else {
                return built
            }
            stack[top - 1].built.append(built)
        }
    }

    /// Appends one top-level thread for each parent loop that no regular
    /// thread reached, so the comments in it are not dropped.
    private static func appendLoops(
        to tree: inout [CommentNode],
        from sorted: [CommentNode],
        children: [String: [CommentNode]]
    ) {
        var reached = Set<String>()
        insertIDs(of: tree, into: &reached)
        let unreached = sorted.filter { !reached.contains($0.id) }
        let byID = Dictionary(unreached.map { ($0.id, $0) }) { first, _ in first }
        var attached = 0
        for comment in unreached where !reached.contains(comment.id) {
            let start = oldestInLoop(above: comment, byID: byID)
            let thread = attach(start, children: children, count: &attached)
            insertIDs(of: [thread], into: &reached)
            tree.append(thread)
        }
    }

    /// Adds the identifiers of `nodes` and all their replies to `reached`.
    private static func insertIDs(of nodes: [CommentNode], into reached: inout Set<String>) {
        var pending = nodes
        while let node = pending.popLast() {
            reached.insert(node.id)
            pending.append(contentsOf: node.replies)
        }
    }

    /// Follows parents up from `comment` and returns the oldest comment in
    /// the loop it ends in, or `comment` when the chain does not loop.
    private static func oldestInLoop(
        above comment: CommentNode,
        byID: [String: CommentNode]
    ) -> CommentNode {
        var chain = [comment]
        var seen: Set<String> = [comment.id]
        while let parent = chain[chain.count - 1].parentID.flatMap({ byID[$0] }) {
            guard seen.insert(parent.id).inserted else {
                break
            }
            chain.append(parent)
        }
        guard let closing = chain[chain.count - 1].parentID,
              let loopStart = chain.firstIndex(where: { $0.id == closing })
        else {
            return comment
        }
        return chain[loopStart...].min(by: compareComments) ?? comment
    }

    /// Extracts a safe comment body from note content.
    private static func bodyText(from content: NoteContent) -> String {
        let keys = ["comment", "review", "metareview", "decision", "summary", "abstract", "title"]
        for key in keys {
            if let text = content.value(key)?.stringValue, !text.isEmpty {
                return text
            }
        }
        return ""
    }

    /// Formats a signature as a display author.
    private static func authorDisplay(from signatures: [String]) -> String {
        guard let first = signatures.first, !first.isEmpty else {
            return "Anonymous"
        }
        let trimmed = first.hasPrefix("~") ? String(first.dropFirst()) : first
        let parts = trimmed.split(separator: "/")
        let last = parts.last.map(String.init) ?? trimmed
        return last.replacingOccurrences(of: "_", with: " ")
    }
}

/// One comment whose replies are still being attached.
private struct TreeFrame {
    /// The comment being built.
    let node: CommentNode
    /// The direct replies, sorted oldest first.
    let children: [CommentNode]
    /// The index of the next reply to visit.
    var next = 0
    /// The replies that are already fully built.
    var built: [CommentNode] = []

    /// Returns the next reply to visit and advances past it, or nil when
    /// every reply was visited.
    mutating func nextChild() -> CommentNode? {
        guard next < children.count else {
            return nil
        }
        next += 1
        return children[next - 1]
    }
}
