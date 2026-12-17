import Foundation
import OpenReviewAPI

extension LiveOpenReviewService {
    /// Fetches all forum notes sequentially with bounded pages.
    func fetchForumNotes(forumID: String) async throws -> [OpenReviewNote] {
        let limit = 1000
        var offset = 0
        var all: [OpenReviewNote] = []
        for _ in 0 ..< 10 {
            let page = try await fetchForumPage(forumID: forumID, offset: offset, limit: limit)
            all.append(contentsOf: page.notes)
            offset += page.notes.count
            if page.notes.count < limit || offset >= (page.total ?? Int.max) { break }
        }
        return all
    }

    /// Fetches one page of forum notes.
    private func fetchForumPage(forumID: String, offset: Int, limit: Int) async throws -> (notes: [OpenReviewNote], total: Int?) {
        let input = Operations.GetNotes.Input(
            query: .init(forum: .init(value1: forumID), sort: .tmdate_colon_asc, limit: limit, offset: offset, count: true)
        )
        return try await run {
            switch try await client.getNotes(input) {
            case let .ok(response):
                let body = try response.body.json
                return ((body.notes ?? []).compactMap(OpenReviewNote.from), body.count)
            case let .default(statusCode, response):
                throw APIErrorMapper.map(statusCode: statusCode, error: try? response.body.json)
            }
        }
    }

    /// Returns the live venue list.
    func venues() async throws -> [Venue] {
        try require(.venueList)
        return try await run {
            let input = Operations.SearchVenues.Input(query: .init(limit: 100))
            let output = try await client.searchVenues(input)
            switch output {
            case let .ok(response):
                let body = try response.body.json
                let groups = body.venues ?? []
                let deadlines = try await fetchVenueDeadlines(groups: groups)
                return groups.compactMap {
                    LiveMapping.venue(
                        from: $0,
                        deadline: Self.submissionID(for: $0).flatMap { deadlines[$0] }
                    )
                }
            case let .default(statusCode, response):
                throw APIErrorMapper.map(
                    statusCode: statusCode,
                    error: try? response.body.json
                )
            }
        }
    }

    /// Returns a venue-specific submission form.
    func submissionForm(venueID: String) async throws -> VenueForm {
        try require(.submissionForm)
        return try await loadVenueForm(venueID: venueID)
    }

    /// Returns selectable live reply audiences.
    func replyAudiences(forumID: String) async throws -> [WriteAudience] {
        try require(.discussionReading)
        return try await fetchReplyInvitations(forumID: forumID)
            .map(\.audience)
    }

    /// Loads and parses a venue submission form.
    func loadVenueForm(venueID: String) async throws -> VenueForm {
        try await loadVenueSubmission(venueID: venueID).form
    }

    /// Loads a venue form and its default note readers.
    func loadVenueSubmission(
        venueID: String
    ) async throws -> (form: VenueForm, readers: [String]) {
        let group = try await fetchGroup(id: venueID)
        guard let content = group.content,
              let submissionID = NoteContent.from(content)
                  .value("submission_id")?.stringValue
        else {
            throw AltReviewError.capabilityUnavailable(
                .submissionForm,
                .unsupported(reason: "Venue has no submission invitation.")
            )
        }
        let invitation = try await fetchInvitation(id: submissionID)
        guard let template = InvitationParser.parseTemplate(invitation),
              let form = InvitationParser.venueForm(
                  invitation: invitation,
                  venueID: venueID
              )
        else {
            throw AltReviewError.malformedResponse
        }
        return (form, template.defaultReaders)
    }

    /// Fetches reply invitations for a forum.
    func fetchReplyInvitations(forumID: String) async throws -> [ReplyInvitation] {
        let input = Operations.GetInvitations.Input(
            query: .init(
                _type: .note,
                replyForum: forumID,
                limit: 100
            )
        )
        return try await run {
            let output = try await client.getInvitations(input)
            switch output {
            case let .ok(response):
                let body = try response.body.json
                return (body.invitations ?? []).compactMap {
                    InvitationParser.replyInvitation($0, forumID: forumID)
                }
            case let .default(statusCode, response):
                throw APIErrorMapper.map(
                    statusCode: statusCode,
                    error: try? response.body.json
                )
            }
        }
    }

    /// Fetches one group by identifier.
    private func fetchGroup(id: String) async throws -> Components.Schemas.Group {
        let input = Operations.GetGroups.Input(query: .init(id: id, limit: 1))
        return try await run {
            let output = try await client.getGroups(input)
            switch output {
            case let .ok(response):
                let body = try response.body.json
                guard let group = body.groups?.first else {
                    throw AltReviewError.accessDenied
                }
                return group
            case let .default(statusCode, response):
                throw APIErrorMapper.map(
                    statusCode: statusCode,
                    error: try? response.body.json
                )
            }
        }
    }

    /// Fetches one invitation by identifier.
    func fetchInvitation(
        id: String
    ) async throws -> Components.Schemas.Invitation {
        let input = Operations.GetInvitations.Input(
            query: .init(id: id, limit: 1)
        )
        return try await run {
            let output = try await client.getInvitations(input)
            switch output {
            case let .ok(response):
                let body = try response.body.json
                guard let invitation = body.invitations?.first else {
                    throw AltReviewError.accessDenied
                }
                return invitation
            case let .default(statusCode, response):
                throw APIErrorMapper.map(
                    statusCode: statusCode,
                    error: try? response.body.json
                )
            }
        }
    }

    /// Reads the submission invitation identifier from a venue group.
    private static func submissionID(for group: Components.Schemas.Group) -> String? {
        group.content.flatMap { NoteContent.from($0).value("submission_id")?.stringValue }
    }

    /// Fetches submission deadlines keyed by invitation identifier.
    private func fetchVenueDeadlines(
        groups: [Components.Schemas.Group]
    ) async throws -> [String: Date] {
        let ids = groups.compactMap(Self.submissionID(for:))
        guard !ids.isEmpty else {
            return [:]
        }
        let input = Operations.GetInvitations.Input(
            query: .init(ids: .init(value2: ids), limit: 1000)
        )
        let output = try await client.getInvitations(input)
        switch output {
        case let .ok(response):
            let body = try response.body.json
            var deadlines: [String: Date] = [:]
            for invitation in body.invitations ?? [] {
                guard let id = invitation.id?.value1, let milliseconds = invitation.duedate?.value1 else { continue }
                deadlines[id] = Date(timeIntervalSince1970: Double(milliseconds) / 1000)
            }
            return deadlines
        case let .default(statusCode, response):
            throw APIErrorMapper.map(
                statusCode: statusCode,
                error: try? response.body.json
            )
        }
    }
}
