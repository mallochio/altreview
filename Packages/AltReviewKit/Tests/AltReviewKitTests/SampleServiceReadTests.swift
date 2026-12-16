@testable import AltReviewKit
import Foundation
import Testing

@Suite("Sample service reads and capability matrix")
struct SampleServiceReadTests {
    @Test("Sample mode reports every fixture feature supported")
    func sampleCapabilities() async {
        let service = AltReviewServiceFactory.make(mode: .sample)
        #expect(service.mode == .sample)
        let matrix = await service.capabilities()
        for feature in Feature.allCases {
            if feature == .liveTaskSync {
                #expect(!matrix.isSupported(feature))
            } else {
                #expect(matrix.isSupported(feature))
                #expect(matrix.state(for: feature) == .supported)
            }
        }
        if case let .unsupported(reason) = matrix.state(for: .liveTaskSync) {
            #expect(!reason.isEmpty)
        } else {
            Issue.record("liveTaskSync must be unsupported.")
        }
    }

    @Test("Disabled live mode gates reads and writes without a transport")
    func disabledLiveCapabilities() async {
        let service = AltReviewServiceFactory.make(mode: .live)
        #expect(service.mode == .live)
        let matrix = await service.capabilities()
        for feature in [
            Feature.feed, .search, .paperReading, .paperPDF, .discussionReading,
            .venueList, .submissionForm, .reply, .submission, .taskCompletion,
            .attachments,
        ] {
            if case .requiresOfficialApproval = matrix.state(for: feature) {
                #expect(!matrix.isSupported(feature))
            } else {
                Issue.record("\(feature) must require official approval.")
            }
        }
        #expect(matrix.state(for: .liveTaskSync) == .unsupported(
            reason: "OpenReview documents no task endpoint; tasks are a web UI concept."
        ))
        for feature in [Feature.notifications, .calendarExport] {
            if case .localOnly = matrix.state(for: feature) {
                #expect(!matrix.isSupported(feature))
            } else {
                Issue.record("\(feature) must be local only.")
            }
        }
    }

    @Test("Disabled live mode throws capability errors for reads and writes")
    func disabledLiveThrows() async {
        let service = AltReviewServiceFactory.make(mode: .live)
        let approval = CapabilityState.requiresOfficialApproval(
            reason: "Live OpenReview reads require written official approval and a signed-in session."
        )
        await expectCapabilityUnavailable(
            { _ = try await service.feed(FeedQuery()) },
            feature: .feed,
            state: approval
        )
        await expectCapabilityUnavailable(
            { _ = try await service.paper(id: "paper") },
            feature: .paperReading,
            state: approval
        )
        let write = CapabilityState.requiresOfficialApproval(
            reason: "Live OpenReview writes require written official approval and explicit confirmation."
        )
        await expectCapabilityUnavailable(
            { _ = try await service.prepareTaskCompletion(taskID: "t1") },
            feature: .taskCompletion,
            state: write
        )
        let audience = WriteAudience(identifier: "id", displayName: "Name", detail: "Detail")
        await expectCapabilityUnavailable(
            { _ = try await service.prepareReply(ReplyDraft(forumID: "f", body: "b", audience: audience)) },
            feature: .reply,
            state: write
        )
        await expectCapabilityUnavailable(
            { _ = try await service.tasks() },
            feature: .liveTaskSync,
            state: .unsupported(reason: "OpenReview documents no task endpoint; tasks are a web UI concept.")
        )
    }

    @Test("Feed filters by venue, topic, search fields, and paginates deterministically")
    func feedFiltering() async throws {
        let service = AltReviewServiceFactory.make(mode: .sample)
        let meridian = try await service.feed(FeedQuery(venueID: "meridian-2026"))
        #expect(meridian.items.map(\.id) == [
            "small-models-long-contexts",
            "sparse-memory-long-horizon-agents",
        ])
        let agents = try await service.feed(FeedQuery(topic: "Agents"))
        #expect(agents.items.map(\.id) == [
            "calibrating-uncertainty-multi-agent-debate",
            "sparse-memory-long-horizon-agents",
        ])
        let all = try await service.feed(FeedQuery(topic: "All", limit: 2))
        #expect(all.items.count == 2)
        #expect(all.totalCount == 6)
        #expect(all.nextCursor == "2")
        let next = try await service.feed(FeedQuery(limit: 2, cursor: all.nextCursor))
        #expect(next.items.map(\.id) == [
            "what-makes-a-retrieval-good",
            "quiet-cost-always-on-assistants",
        ])
        #expect(next.nextCursor == "4")
    }

    @Test("Search covers title, authors, keywords, abstract, venue, and editorial gist")
    func searchFields() async throws {
        let service = AltReviewServiceFactory.make(mode: .sample)
        let byGist = try await service.feed(FeedQuery(searchText: "calm pauses"))
        #expect(byGist.items.map(\.id) == ["interfaces-that-wait"])
        let byAuthor = try await service.feed(FeedQuery(searchText: "Noor Vela"))
        #expect(byAuthor.items.map(\.id) == ["what-makes-a-retrieval-good"])
        let byVenue = try await service.feed(FeedQuery(searchText: "Human Factors"))
        #expect(byVenue.items.map(\.id) == ["quiet-cost-always-on-assistants"])
        let byKeyword = try await service.feed(FeedQuery(searchText: "long-horizon"))
        #expect(byKeyword.items.map(\.id) == ["sparse-memory-long-horizon-agents"])
        let combined = try await service.feed(FeedQuery(venueID: "meridian-2026", topic: "Efficiency"))
        #expect(combined.items.map(\.id) == [
            "small-models-long-contexts",
            "sparse-memory-long-horizon-agents",
        ])
        await expectAltReviewError(
            { _ = try await service.feed(FeedQuery(limit: 0)) },
            equals: .invalidInput("Limit must be positive.")
        )
        await expectAltReviewError(
            { _ = try await service.feed(FeedQuery(cursor: "bad")) },
            equals: .invalidInput("Invalid pagination cursor.")
        )
    }

    @Test("Paper, discussion, PDF, venues, forms, audiences, and tasks read from fixtures")
    func sampleReads() async throws {
        let service = AltReviewServiceFactory.make(mode: .sample)
        let paper = try await service.paper(id: "small-models-long-contexts")
        #expect(paper.title == "Small Models, Long Contexts")
        let discussion = try await service.discussion(forumID: paper.id)
        #expect(discussion.items.count == 2)
        #expect(discussion.items[0].replies.count == 1)
        #expect(discussion.items[0].replies[0].replies.count == 1)
        let pdf = try await service.paperPDF(id: paper.id)
        #expect(pdf.starts(with: Data("%PDF-".utf8)))
        #expect(try await service.venues().count == 4)
        let form = try await service.submissionForm(venueID: "meridian-2026")
        #expect(form.fields.count == 6)
        let audiences = try await service.replyAudiences(forumID: paper.id)
        #expect(audiences.count == 2)
        #expect(try await service.tasks().count == 6)
        await expectCapabilityUnavailable(
            { _ = try await service.submissionForm(venueID: "human-factors-2026") },
            feature: .submissionForm,
            state: .unsupported(reason: "This venue does not accept sample submissions.")
        )
        await expectAltReviewError(
            { _ = try await service.paper(id: "missing") },
            equals: .invalidInput("Unknown paper identifier.")
        )
    }
}
