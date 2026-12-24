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
    static func buildTree(from comments: [CommentNode]) -> [CommentNode] {
        let ids = Set(comments.map(\.id))
        var byParent: [String: [CommentNode]] = [:]
        var roots: [CommentNode] = []
        for comment in comments.sorted(by: compareComments) {
            if let parent = comment.parentID, ids.contains(parent) {
                byParent[parent, default: []].append(comment)
            } else {
                roots.append(comment)
            }
        }
        return roots.map { attach($0, children: byParent, visited: []) }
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

    /// Attaches nested children to one comment.
    private static func attach(
        _ node: CommentNode,
        children: [String: [CommentNode]],
        visited: Set<String>
    ) -> CommentNode {
        guard !visited.contains(node.id) else {
            return node
        }
        var nextVisited = visited
        nextVisited.insert(node.id)
        let nested = (children[node.id] ?? []).map {
            attach($0, children: children, visited: nextVisited)
        }
        return node.withReplies(nested)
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
