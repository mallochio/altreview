import Foundation
import OpenAPIRuntime
import OpenReviewAPI

/// The live OpenReview service used only when approvals are configured.
actor LiveOpenReviewService: AltReviewService {
    /// The fixed live mode.
    nonisolated let mode: AppMode = .live
    /// The OpenReview server.
    let server: OpenReviewServer
    /// The retrying transport with cookie injection.
    let transport: any ClientTransport
    /// The generated OpenReview client.
    let client: OpenReviewAPI.Client
    /// The signed-in viewer identity.
    let viewer: ViewerIdentity
    /// The approval configuration.
    let configuration: ServiceConfiguration
    /// The preview and confirmation ledger.
    let ledger = PreviewLedger()
    /// The injectable clock.
    let now: @Sendable () -> Date
    /// The injectable token generator.
    let makeToken: @Sendable () -> String
    /// The injectable idempotency key generator.
    let makeKey: @Sendable () -> String
    /// The injectable identifier generator.
    let makeID: @Sendable () -> String

    /// Creates a live service from injected dependencies.
    init(dependencies: LiveServiceDependencies) {
        let cookie = CookieTransport(
            base: dependencies.transport,
            accessToken: dependencies.accessToken
        )
        let retrying = RetryingTransport(
            base: cookie,
            policy: dependencies.retryPolicy
        )
        server = dependencies.server
        transport = retrying
        client = OpenReviewAPI.Client(
            serverURL: dependencies.server.url,
            transport: retrying
        )
        viewer = dependencies.viewer
        configuration = dependencies.configuration
        now = dependencies.now
        makeToken = dependencies.makeToken
        makeKey = dependencies.makeKey
        makeID = dependencies.makeID
    }

    /// Returns the live capability matrix.
    func capabilities() async -> CapabilityMatrix {
        .live(configuration: configuration)
    }

    /// Returns the live feed or search page.
    func feed(_ query: FeedQuery) async throws -> Page<Paper> {
        guard query.limit > 0 else {
            throw AltReviewError.invalidInput("Limit must be positive.")
        }
        let offset = try Cursor.offset(query.cursor)
        let search = query.searchText?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let topic = query.topic?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let isSearch = !search.isEmpty || (!topic.isEmpty && topic.lowercased() != "all")
        try require(isSearch ? .search : .feed)
        let page: Page<Paper>
        if isSearch {
            let term = !search.isEmpty ? search : topic
            page = try await searchPapers(term: term, venueID: query.venueID, offset: offset, limit: query.limit)
        } else {
            page = try await listPapers(venueID: query.venueID, offset: offset, limit: query.limit)
        }
        return Page(
            items: filterTopic(page.items, topic: topic),
            totalCount: page.totalCount,
            nextCursor: page.nextCursor
        )
    }

    /// Returns one readable paper.
    func paper(id: String) async throws -> Paper {
        try require(.paperReading)
        guard let note = try await fetchNote(id: id),
              let paper = LiveMapping.paper(from: note, viewer: viewer)
        else {
            throw AltReviewError.accessDenied
        }
        return paper
    }

    /// Returns paginated top-level threaded comments.
    func discussion(forumID: String, cursor: String?) async throws -> Page<CommentNode> {
        try require(.discussionReading)
        let offset = try Cursor.offset(cursor)
        let notes = try await fetchForumNotes(forumID: forumID)
        let comments = notes.compactMap { note -> CommentNode? in
            guard note.id != forumID else {
                return nil
            }
            return LiveMapping.comment(from: note, forumID: forumID, viewer: viewer)
        }
        let tree = LiveMapping.buildTree(from: comments)
        let pageSize = 20
        let start = min(offset, tree.count)
        let end = min(start + pageSize, tree.count)
        let next = end < tree.count ? String(end) : nil
        return Page(
            items: Array(tree[start ..< end]),
            totalCount: tree.count,
            nextCursor: next
        )
    }

    /// Always reports that live task sync is unsupported.
    func tasks() async throws -> [TaskItem] {
        throw AltReviewError.capabilityUnavailable(
            .liveTaskSync,
            .unsupported(reason: "OpenReview documents no task endpoint; tasks are a web UI concept.")
        )
    }

    /// Requires a supported capability and an authenticated viewer.
    func require(_ feature: Feature) throws {
        let state = CapabilityMatrix.live(configuration: configuration)
            .state(for: feature)
        guard case .supported = state else {
            throw AltReviewError.capabilityUnavailable(feature, state)
        }
        guard viewer.isAuthenticated else {
            throw AltReviewError.unauthenticated
        }
    }

    /// Runs an API operation and maps transport or decoding failures.
    func run<T>(_ operation: () async throws -> T) async throws -> T {
        do {
            return try await operation()
        } catch let error as AltReviewError {
            throw error
        } catch is CancellationError {
            throw AltReviewError.cancelled
        } catch let error as ClientError {
            if error.underlyingError is DecodingError {
                throw AltReviewError.malformedResponse
            }
            throw AltReviewError.serverUnavailable
        } catch is DecodingError {
            throw AltReviewError.malformedResponse
        } catch {
            throw AltReviewError.serverUnavailable
        }
    }

    /// Searches OpenReview notes.
    private func searchPapers(
        term: String,
        venueID: String?,
        offset: Int,
        limit: Int
    ) async throws -> Page<Paper> {
        let input = Operations.SearchNotes.Input(
            query: .init(
                term: term,
                content: .all,
                source: .forum,
                venueid: venueID,
                limit: limit,
                offset: offset,
                count: true
            )
        )
        return try await run {
            let output = try await client.searchNotes(input)
            switch output {
            case let .ok(response):
                let body = try response.body.json
                let notes = (body.notes ?? []).compactMap(OpenReviewNote.from)
                return paperPage(notes, total: body.count, offset: offset, limit: limit, includesReplies: true)
            case let .default(statusCode, response):
                throw APIErrorMapper.map(statusCode: statusCode, error: try? response.body.json)
            }
        }
    }

    /// Lists OpenReview notes from a venue.
    private func listPapers(
        venueID: String?,
        offset: Int,
        limit: Int
    ) async throws -> Page<Paper> {
        let input = Operations.GetNotes.Input(
            query: .init(
                content_venueid: venueID,
                details: "replyCount",
                sort: .tmdate_colon_desc,
                limit: limit,
                offset: offset,
                count: true
            )
        )
        return try await run {
            let output = try await client.getNotes(input)
            switch output {
            case let .ok(response):
                let body = try response.body.json
                let notes = (body.notes ?? []).compactMap(OpenReviewNote.from)
                return paperPage(notes, total: body.count, offset: offset, limit: limit, includesReplies: false)
            case let .default(statusCode, response):
                throw APIErrorMapper.map(statusCode: statusCode, error: try? response.body.json)
            }
        }
    }

    /// Fetches one note by identifier.
    func fetchNote(id: String) async throws -> OpenReviewNote? {
        let input = Operations.GetNotes.Input(
            query: .init(id: id, details: "replyCount")
        )
        return try await run {
            let output = try await client.getNotes(input)
            switch output {
            case let .ok(response):
                let body = try response.body.json
                return (body.notes ?? []).compactMap(OpenReviewNote.from).first
            case let .default(statusCode, response):
                throw APIErrorMapper.map(
                    statusCode: statusCode,
                    error: try? response.body.json
                )
            }
        }
    }

    /// Maps readable notes while advancing the cursor by the server page size.
    private func paperPage(_ notes: [OpenReviewNote], total: Int?, offset: Int, limit: Int, includesReplies: Bool) -> Page<Paper> {
        let papers = notes.filter { includesReplies || $0.replyto == nil }
            .compactMap { LiveMapping.paper(from: $0, viewer: viewer) }
        return Page(items: papers, totalCount: total, nextCursor: Cursor.next(offset: offset, pageCount: notes.count, limit: limit, total: total))
    }

    /// Filters papers by keyword or primary area.
    private func filterTopic(_ papers: [Paper], topic: String) -> [Paper] {
        let trimmed = topic.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed.lowercased() == "all" {
            return papers
        }
        let lower = trimmed.lowercased()
        return papers.filter { paper in
            if paper.primaryArea?.lowercased() == lower {
                return true
            }
            return paper.keywords.contains { $0.lowercased() == lower }
        }
    }
}
