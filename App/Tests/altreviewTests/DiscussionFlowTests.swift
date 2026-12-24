@testable import altreview
import AltReviewKit
import Testing

struct DiscussionFlowTests {
    @MainActor
    @Test func refreshIncludesConfirmedReplyBeyondFirstPage() async throws {
        let service = AltReviewServiceFactory.make(mode: .sample)
        let model = AppModel(dependencies: AppDependencies(service: service))
        let paper = try await model.loadPaper(id: "small-models-long-contexts")
        let audience = try #require(await model.replyAudiences(for: paper).first)
        for index in 1 ... 21 {
            let preview = try await model.prepareReply(paper: paper, parentID: nil, body: "Synthetic reply \(index)", audience: audience)
            _ = try await model.confirmReply(preview)
        }
        let comments = try await model.discussion(for: paper)
        #expect(comments.filter(\.isMock).count == 21)
        #expect(comments.last?.body == "Synthetic reply 21")
        #expect(model.replyCounts[paper.id] == 25)
    }
}
