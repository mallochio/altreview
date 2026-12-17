@testable import AltReviewKit
import Foundation
import Testing

@Suite("Synthetic sample fixtures")
struct SampleFixturesTests {
    @Test("Six design papers are present with synthetic editorial fields")
    func papers() {
        #expect(SampleFixtures.papers.count == 6)
        let titles = SampleFixtures.papers.map(\.title)
        #expect(titles == [
            "Small Models, Long Contexts",
            "Calibrating Uncertainty in Multi-Agent Debate",
            "What Makes a Retrieval Good?",
            "The Quiet Cost of Always-On Assistants",
            "Sparse Memory for Long-Horizon Agents",
            "Interfaces That Wait: Designing for Reflection",
        ])
        for paper in SampleFixtures.papers {
            let editorial = paper.editorial
            #expect(editorial != nil)
            #expect(editorial?.abstractParagraphs.count == 3)
            #expect(editorial?.keyPoints.count == 3)
            #expect((editorial?.coverIndex ?? -1) >= 0)
            #expect((editorial?.coverIndex ?? 5) <= 4)
            #expect(paper.abstract == editorial?.abstractParagraphs.joined(separator: "\n\n"))
            #expect(paper.pdfAvailable)
        }
    }

    @Test("Topics and fictional venues match the design study")
    func topicsAndVenues() {
        #expect(SampleFixtures.topics == ["All", "Efficiency", "Agents", "Retrieval", "HCI"])
        #expect(SampleFixtures.venues.count == 4)
        #expect(Set(SampleFixtures.venues.map(\.name)) == [
            "MERIDIAN 2026",
            "Cognition & Systems 2026",
            "Human Factors 2026",
            "Systems 2026",
        ])
        #expect(SampleFixtures.venues.filter(\.acceptsSubmissions).count == 2)
    }

    @Test("Six tasks cover pending and completed states")
    func tasks() {
        #expect(SampleFixtures.tasks.count == 6)
        #expect(SampleFixtures.tasks.map(\.id) == ["t1", "t2", "t3", "t4", "t5", "t6"])
        #expect(SampleFixtures.tasks.filter { !$0.isCompleted }.map(\.id) == ["t1", "t2", "t3"])
        #expect(SampleFixtures.tasks.filter(\.isCompleted).map(\.id) == ["t4", "t5", "t6"])
        #expect(SampleFixtures.tasks.allSatisfy { $0.source == .sample })
        #expect(Set(SampleFixtures.tasks.compactMap(\.paperID)) == Set(SampleFixtures.papers.map(\.id)))
    }

    @Test("At least two distinct venue forms include attachment rules")
    func forms() {
        #expect(SampleFixtures.forms.count >= 2)
        let meridian = SampleFixtures.form(venueID: "meridian-2026")
        let cognition = SampleFixtures.form(venueID: "cognition-systems-2026")
        #expect(meridian?.fields.map(\.id) == [
            "title", "abstract", "authors", "keywords", "primaryArea", "consent",
        ])
        #expect(cognition?.fields.map(\.id) == [
            "title", "abstract", "authors", "track", "artifactLink", "consent",
        ])
        #expect(meridian?.attachments.first?.maxBytesPerFile == 20 * 1024 * 1024)
        #expect(cognition?.attachments.count == 2)
        #expect(cognition?.attachments.last?.allowedExtensions == ["pdf", "zip"])
        #expect(cognition?.attachments.last?.maxFileCount == 2)
    }

    @Test("Every paper has a threaded synthetic discussion")
    func discussions() {
        for paper in SampleFixtures.papers {
            let nodes = SampleFixtures.discussion(forumID: paper.id)
            #expect(!nodes.isEmpty)
            #expect(nodes.contains { !$0.replies.isEmpty })
            #expect(nodes.allSatisfy { $0.forumID == paper.id && !$0.isMock })
            #expect(SampleFixtures.replyAudiences(forumID: paper.id).count == 2)
        }
        let audiences = SampleFixtures.replyAudiences(forumID: "small-models-long-contexts")
        #expect(audiences.map(\.identifier) == ["readers:everyone", "readers:paperReaders"])
        #expect(audiences[0].detail != audiences[1].detail)
    }

    @Test("Every paper has a valid minimal synthetic PDF")
    func pdfs() throws {
        for paper in SampleFixtures.papers {
            let data = try #require(SampleFixtures.pdf(paperID: paper.id))
            #expect(data.starts(with: Data("%PDF-".utf8)))
            #expect(data.suffix(6) == Data("%%EOF\n".utf8))
            let text = try #require(String(data: data, encoding: .utf8))
            #expect(text.contains("/Type /Page"))
            #expect(text.contains("altreview synthetic sample PDF"))
            #expect(text.contains("Synthetic sample content"))
        }
        #expect(SampleFixtures.pdf(paperID: "missing") == nil)
    }
}
