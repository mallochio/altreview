import Foundation

/// The in-memory sample-mode service backed only by synthetic fixtures.
actor SampleAltReviewService: AltReviewService {
    /// The fixed sample mode.
    nonisolated let mode: AppMode = .sample
    /// The injectable clock.
    let now: @Sendable () -> Date
    /// The injectable token generator.
    let makeToken: @Sendable () -> String
    /// The injectable idempotency key generator.
    let makeKey: @Sendable () -> String
    /// The injectable identifier generator.
    let makeID: @Sendable () -> String
    /// The preview and confirmation ledger.
    let ledger = PreviewLedger()
    /// Optional file for restoring confirmed sample discussions.
    private let repliesFile: URL?
    /// Confirmed mock reply overlays keyed by forum identifier.
    private lazy var discussionOverlays: [String: [CommentNode]] = {
        guard let repliesFile, let data = try? Data(contentsOf: repliesFile) else { return [:] }
        return (try? JSONDecoder().decode([String: [CommentNode]].self, from: data)) ?? [:]
    }()

    /// Confirmed sample task completion overlays keyed by task identifier.
    var taskOverlays: [String: Bool] = [:]

    /// Creates a sample service.
    init(
        now: @escaping @Sendable () -> Date = { Date() },
        makeToken: @escaping @Sendable () -> String = { UUID().uuidString },
        makeKey: @escaping @Sendable () -> String = { UUID().uuidString },
        makeID: @escaping @Sendable () -> String = { UUID().uuidString },
        repliesFile: URL? = nil
    ) {
        self.now = now
        self.makeToken = makeToken
        self.makeKey = makeKey
        self.makeID = makeID
        self.repliesFile = repliesFile
    }

    /// Returns the sample capability matrix.
    func capabilities() async -> CapabilityMatrix {
        .sample
    }

    /// Returns filtered, deterministic sample feed results.
    func feed(_ query: FeedQuery) async throws -> Page<Paper> {
        guard query.limit > 0 else {
            throw AltReviewError.invalidInput("Limit must be positive.")
        }
        let offset = try cursorOffset(query.cursor)
        let filtered = query.filterLocalPapers(SamplePaperFixtures.papers)
        let start = min(offset, filtered.count)
        let end = min(start + query.limit, filtered.count)
        let items = filtered[start ..< end].map(withReplyCount)
        let next = end < filtered.count ? String(end) : nil
        return Page(items: items, totalCount: filtered.count, nextCursor: next)
    }

    /// Returns one sample paper.
    func paper(id: String) async throws -> Paper {
        guard let paper = SampleFixtures.paper(id: id) else {
            throw AltReviewError.invalidInput("Unknown paper identifier.")
        }
        return withReplyCount(paper)
    }

    /// Returns the known sample papers among `ids`.
    func papers(ids: [String]) async throws -> [Paper] {
        ids.compactMap(SampleFixtures.paper(id:))
    }

    /// Returns paginated top-level sample comments.
    func discussion(forumID: String, cursor: String?) async throws -> Page<CommentNode> {
        guard SampleFixtures.paper(id: forumID) != nil else {
            throw AltReviewError.invalidInput("Unknown forum identifier.")
        }
        let nodes = currentDiscussion(forumID: forumID)
        let offset = try cursorOffset(cursor)
        let pageSize = 20
        let start = min(offset, nodes.count)
        let end = min(start + pageSize, nodes.count)
        let next = end < nodes.count ? String(end) : nil
        return Page(
            items: Array(nodes[start ..< end]),
            totalCount: nodes.count,
            nextCursor: next
        )
    }

    /// Returns synthetic PDF bytes for a sample paper.
    func paperPDF(id: String) async throws -> Data {
        guard SampleFixtures.paper(id: id) != nil else {
            throw AltReviewError.invalidInput("Unknown paper identifier.")
        }
        guard let data = SampleFixtures.pdf(paperID: id) else {
            throw AltReviewError.capabilityUnavailable(
                .paperPDF,
                .unsupported(reason: "PDF is not available for this sample paper.")
            )
        }
        return data
    }

    /// Returns the fictional venues.
    func venues() async throws -> [Venue] {
        SampleVenueFixtures.venues
    }

    /// Returns a venue-specific sample submission form.
    func submissionForm(venueID: String) async throws -> VenueForm {
        guard let venue = SampleFixtures.venue(id: venueID) else {
            throw AltReviewError.invalidInput("Unknown venue identifier.")
        }
        guard venue.acceptsSubmissions, let form = SampleFixtures.form(venueID: venueID) else {
            throw AltReviewError.capabilityUnavailable(
                .submissionForm,
                .unsupported(reason: "This venue does not accept sample submissions.")
            )
        }
        return form
    }

    /// Returns selectable reply audiences for a sample forum.
    func replyAudiences(forumID: String) async throws -> [WriteAudience] {
        guard SampleFixtures.paper(id: forumID) != nil else {
            throw AltReviewError.invalidInput("Unknown forum identifier.")
        }
        return SampleFixtures.replyAudiences(forumID: forumID)
    }

    /// Returns sample tasks with in-memory completion state.
    func tasks() async throws -> [TaskItem] {
        currentTasks()
    }

    /// Returns the current discussion including confirmed mock replies.
    func currentDiscussion(forumID: String) -> [CommentNode] {
        if let overlay = discussionOverlays[forumID] {
            return overlay
        }
        guard let paper = SampleFixtures.paper(id: forumID) else {
            return []
        }
        return SampleDiscussionFixtures.discussion(for: paper)
    }

    /// Returns the paper with the size of its current discussion as its reply count.
    func withReplyCount(_ paper: Paper) -> Paper {
        var counted = paper
        counted.replyCount = CommentNode.count(in: currentDiscussion(forumID: paper.id))
        return counted
    }

    /// Records a confirmed reply before publishing it in the discussion.
    func recordReply(_ reply: CommentNode) throws {
        let current = currentDiscussion(forumID: reply.forumID)
        var updated = discussionOverlays
        updated[reply.forumID] = CommentTree.inserting(reply, into: current)
        if let repliesFile {
            try FileManager.default.createDirectory(at: repliesFile.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(updated).write(to: repliesFile, options: .atomic)
        }
        discussionOverlays = updated
    }

    /// Returns sample tasks with overlays applied.
    func currentTasks() -> [TaskItem] {
        SampleTaskFixtures.tasks.map { task in
            guard let completed = taskOverlays[task.id] else {
                return task
            }
            return TaskItem(
                id: task.id,
                title: task.title,
                paperID: task.paperID,
                paperTitle: task.paperTitle,
                dueDate: task.dueDate,
                kind: task.kind,
                source: task.source,
                isCompleted: completed
            )
        }
    }

    /// Builds a preview with fresh token, key, identifier, and expiry.
    func makeSamplePreview(_ draft: PreviewDraft) -> WritePreview {
        makePreview(
            draft,
            now: now(),
            token: makeToken(),
            idempotencyKey: makeKey(),
            id: "preview-\(makeID())"
        )
    }

    /// Parses a cursor into a non-negative offset.
    private func cursorOffset(_ cursor: String?) throws -> Int {
        guard let cursor, !cursor.isEmpty else {
            return 0
        }
        guard let value = Int(cursor), value >= 0 else {
            throw AltReviewError.invalidInput("Invalid pagination cursor.")
        }
        return value
    }
}
