@testable import AltReviewKit
import Foundation
import Testing

@Suite("Live OpenReview reads with mocked transport")
struct LiveServiceReadTests {
    @Test("Live feed maps notes, redacts restricted fields, and excludes hidden notes")
    func feedRedaction() async throws {
        let visible = makePaperJSON(
            id: "paper-1",
            title: "Visible Paper",
            contentOverrides: [
                "authors": ["value": ["Hidden Author"], "readers": ["LiveVenue/Chairs"]],
            ]
        )
        let hidden = makePaperJSON(
            id: "paper-2",
            title: "Hidden Paper",
            readers: ["LiveVenue/Chairs"]
        )
        let mock = MockTransport(responses: [
            MockResponse.json(makeNotesResponse([visible, hidden])),
        ])
        let service = makeLiveService(transport: mock, configuration: approvedReadConfig())
        let page = try await service.feed(FeedQuery(venueID: "LiveVenue", limit: 10))
        #expect(page.items.count == 1)
        #expect(page.items[0].id == "paper-1")
        #expect(page.items[0].title == "Visible Paper")
        #expect(page.items[0].authors.isEmpty)
        #expect(page.items[0].venue == "Live Venue")
        #expect(page.items[0].pdfAvailable)
        #expect(page.items[0].editorial == nil)
        #expect(page.items[0].replyCount == 2)
        let request = try #require(await mock.allRequests().first)
        #expect(request.operationID == "getNotes")
        #expect(request.path.contains("content.venueid=LiveVenue"))
        #expect(request.cookie == "openreview.accessToken=sample-token")
    }

    @Test("Live search maps results and filters topics locally")
    func search() async throws {
        let agents = makePaperJSON(id: "paper-1", title: "Agents Paper")
        let other = makePaperJSON(
            id: "paper-2",
            title: "Other Paper",
            contentOverrides: ["keywords": ["value": ["retrieval"]]]
        )
        let mock = MockTransport(responses: [
            MockResponse.json(makeNotesResponse([agents, other])),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedReadConfig()
        )
        let page = try await service.feed(
            FeedQuery(searchText: "paper", topic: "Agents", limit: 10)
        )
        #expect(page.items.map(\.id) == ["paper-1"])
        let request = try #require(await mock.allRequests().first)
        #expect(request.operationID == "searchNotes")
        #expect(request.path.contains("term=paper"))
        #expect(request.path.contains("content=all"))
    }

    @Test("Live paper read returns accessDenied for unreadable notes")
    func paperAccess() async {
        let hidden = makePaperJSON(
            id: "paper-1",
            readers: ["LiveVenue/Chairs"]
        )
        let mock = MockTransport(responses: [
            MockResponse.json(makeNotesResponse([hidden])),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedReadConfig()
        )
        await expectAltReviewError(
            { _ = try await service.paper(id: "paper-1") },
            equals: .accessDenied
        )
    }

    @Test("Live discussion builds a tree and excludes unreadable replies")
    func discussion() async throws {
        let forum = makePaperJSON(id: "paper-1")
        let top = makeCommentJSON(id: "c1", forum: "paper-1", parent: nil, body: "Top comment")
        let nested = makeCommentJSON(id: "c2", forum: "paper-1", parent: "c1", body: "Nested comment")
        let hidden = encodeJSON([
            "id": "c3",
            "forum": "paper-1",
            "replyto": "paper-1",
            "invitations": ["LiveVenue/Submission1/-/Official_Comment"],
            "content": ["comment": ["value": "Hidden"]],
            "readers": ["LiveVenue/Chairs"],
            "writers": ["LiveVenue"],
            "signatures": ["~Reviewer2"],
            "cdate": 1_767_225_600_000,
        ])
        let mock = MockTransport(responses: [
            MockResponse.json(makeNotesResponse([forum, top, nested, hidden])),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedReadConfig()
        )
        let page = try await service.discussion(forumID: "paper-1", cursor: nil)
        #expect(page.items.count == 1)
        #expect(page.items[0].id == "c1")
        #expect(page.items[0].replies.map(\.id) == ["c2"])
        #expect(page.items[0].author == "Reviewer1")
    }

    @Test("Live discussion with more than 20 roots downloads the forum once")
    func discussionFetchesForumOnce() async throws {
        let roots = (0 ..< 45).map { makeCommentJSON(id: "c\($0)", forum: "paper-1", parent: nil, body: "Root \($0)") }
        let reply = makeCommentJSON(id: "r1", forum: "paper-1", parent: "c44", body: "Reply")
        let forum = MockResponse.json(makeNotesResponse([makePaperJSON(id: "paper-1")] + roots + [reply]))
        let mock = MockTransport(responses: [forum, forum, forum])
        let service = makeLiveService(transport: mock, configuration: approvedReadConfig())
        var loaded: [CommentNode] = []
        var cursor: String?
        repeat {
            let page = try await service.discussion(forumID: "paper-1", cursor: cursor)
            loaded += page.items
            cursor = page.nextCursor
        } while cursor != nil
        #expect(await mock.allRequests().count == 1)
        #expect(loaded.count == 45)
        #expect(Set(loaded.map(\.id)) == Set((0 ..< 45).map { "c\($0)" }))
        #expect(loaded.first { $0.id == "c44" }?.replies.map(\.id) == ["r1"])
    }

    @Test("Live venues and submission forms parse groups and invitations")
    func venuesAndForm() async throws {
        let group = makeGroupJSON(id: "LiveVenue")
        let invitation = makeSubmissionInvitationJSON()
        let mock = MockTransport(responses: [
            MockResponse.json(makeVenuesResponse([group])),
            MockResponse.json(makeInvitationsResponse([invitation])),
            MockResponse.json(makeGroupResponse([group])),
            MockResponse.json(makeInvitationsResponse([invitation])),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedReadConfig()
        )
        let venues = try await service.venues()
        #expect(venues.count == 1)
        #expect(venues[0].id == "LiveVenue")
        #expect(venues[0].name == "Live Venue")
        #expect(venues[0].shortName == "LV")
        #expect(venues[0].acceptsSubmissions)
        #expect(venues[0].submissionDeadline != nil)
        let form = try await service.submissionForm(venueID: "LiveVenue")
        #expect(form.id == "LiveVenue/-/Submission")
        #expect(form.fields.map(\.id) == ["title", "abstract", "authors", "consent"])
        #expect(form.fields.first { $0.id == "abstract" }?.kind == .longText)
        #expect(form.fields.first { $0.id == "authors" }?.kind == .authors)
        #expect(form.fields.first { $0.id == "consent" }?.kind == .consent)
        #expect(form.attachments.count == 1)
        #expect(form.attachments[0].allowedExtensions == ["pdf"])
        #expect(form.attachments[0].maxBytesPerFile == 20 * 1024 * 1024)
        #expect(form.audienceSummary == "Visible to everyone.")
    }

    @Test("Live reply audiences and PDFs enforce access, type, and size")
    func audiencesAndPDF() async throws {
        let note = makePaperJSON(id: "paper-1")
        let invitation = makeReplyInvitationJSON()
        let pdf = try #require(SampleFixtures.pdf(paperID: "small-models-long-contexts"))
        let mock = MockTransport(responses: [
            MockResponse.json(makeInvitationsResponse([invitation])),
            MockResponse.json(makeNotesResponse([note])),
            MockResponse(statusCode: 200, headers: ["Content-Type": "application/pdf"], body: pdf),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedReadConfig()
        )
        let audiences = try await service.replyAudiences(forumID: "paper-1")
        #expect(audiences.count == 1)
        #expect(audiences[0].identifier == "LiveVenue/Submission1/-/Official_Comment")
        #expect(audiences[0].displayName == "Official Comment")
        #expect(audiences[0].detail == "Visible to everyone.")
        let data = try await service.paperPDF(id: "paper-1")
        #expect(data == pdf)
        let requests = await mock.allRequests()
        #expect(requests.last?.operationID == "getPdf")
        #expect(requests.last?.path.hasPrefix("/pdf?id=paper-1") == true)
        #expect(requests.last?.cookie == "openreview.accessToken=sample-token")
    }

    @Test("Live PDF does not request a file removed by field visibility")
    func restrictedPDF() async {
        let note = makePaperJSON(
            id: "paper-1",
            contentOverrides: ["pdf": ["value": "/pdf/private.pdf", "readers": ["LiveVenue/Chairs"]]]
        )
        let mock = MockTransport(responses: [MockResponse.json(makeNotesResponse([note]))])
        let service = makeLiveService(transport: mock, configuration: approvedReadConfig())
        await expectAltReviewError({ _ = try await service.paperPDF(id: "paper-1") }, equals: .accessDenied)
        let requests = await mock.allRequests()
        #expect(requests.map(\.operationID) == ["getNotes"])
    }

    @Test("Live PDF rejects non-PDF content and live tasks stay unsupported")
    func pdfTypeAndTasks() async {
        let note = makePaperJSON(id: "paper-1")
        let html = Data("<html>not a pdf</html>".utf8)
        let mock = MockTransport(responses: [
            MockResponse.json(makeNotesResponse([note])),
            MockResponse(statusCode: 200, headers: ["Content-Type": "text/html"], body: html),
        ])
        let service = makeLiveService(
            transport: mock,
            configuration: approvedReadConfig()
        )
        await expectAltReviewError(
            { _ = try await service.paperPDF(id: "paper-1") },
            equals: .unsupportedContentType("text/html")
        )
        await expectCapabilityUnavailable(
            { _ = try await service.tasks() },
            feature: .liveTaskSync,
            state: .unsupported(reason: "OpenReview documents no task endpoint; tasks are a web UI concept.")
        )
        await expectCapabilityUnavailable(
            { _ = try await service.prepareTaskCompletion(taskID: "t1") },
            feature: .liveTaskSync,
            state: .unsupported(reason: "OpenReview documents no task endpoint; tasks are a web UI concept.")
        )
    }

    @Test("Live service without approval never touches the mock transport")
    func disabledLiveNoRequests() async {
        let mock = MockTransport(responses: [MockResponse.json("{}")])
        let service = makeLiveService(
            transport: mock,
            configuration: .disabledLive
        )
        await expectCapabilityUnavailable(
            { _ = try await service.feed(FeedQuery()) },
            feature: .feed,
            state: .requiresOfficialApproval(
                reason: "Live OpenReview reads require written official approval and a signed-in session."
            )
        )
        #expect(await mock.allRequests().isEmpty)
    }

    @Test("API errors map to public errors", arguments: [
        (403, "ChallengeRequiredError", AltReviewError.unauthenticated),
        (403, "HumanVerificationRequiredError", .accessDenied),
        (426, "ClientVersionError", .invalidInput("OpenReview rejected the client version.")),
    ])
    func apiErrors(status: Int, name: String, expected: AltReviewError) async {
        let body = makeErrorResponse(status: status, name: name, message: "Synthetic error")
        let mock = MockTransport(responses: [MockResponse.json(body, statusCode: status)])
        let service = makeLiveService(transport: mock, configuration: approvedReadConfig())
        await expectAltReviewError({ _ = try await service.paper(id: "p") }, equals: expected)
    }
}
