@testable import altreview
import AltReviewKit
import Foundation
import Testing

@MainActor
struct FeedStateTests {
    @Test func savedPapersRespectEveryActiveFilter() async throws {
        let model = makeModel(store: LocalStore(baseDirectory: testDirectory()))
        await model.bootstrap()
        await model.selectTopic("Agents")
        await model.setSavedOnly(true)
        #expect(model.displayedPapers.isEmpty)
        #expect(!model.hasBookmarks)

        let paper = try await model.loadPaper(id: "small-models-long-contexts")
        await model.toggleSaved(paper)
        #expect(model.displayedPapers.isEmpty)
        #expect(model.hasBookmarks)

        await model.selectTopic("Efficiency")
        model.searchText = " Avery Lumen "
        #expect(model.displayedPapers.map(\.id) == [paper.id])
        await model.selectVenue("cognition-systems-2026")
        #expect(model.displayedPapers.isEmpty)
        await model.selectVenue("meridian-2026")
        #expect(model.displayedPapers.map(\.id) == [paper.id])
        model.searchText = "not a matching search"
        #expect(model.displayedPapers.isEmpty)
        await model.clearFilters(keepSaved: true)
        #expect(model.savedOnly)
        #expect(model.displayedPapers.map(\.id) == [paper.id])
    }

    @Test func successfulPaginationRetryClearsPreviousError() async {
        let model = makeModel(store: LocalStore(baseDirectory: testDirectory()))
        model.nextCursor = "invalid"
        await model.loadMoreFeed()
        #expect(model.feedError != nil)

        model.nextCursor = "1"
        await model.loadMoreFeed()
        #expect(!model.displayedPapers.isEmpty)
        #expect(model.feedError == nil)
    }

    @Test func reapplyingTheSameSearchKeepsLoadedPapers() async {
        let model = makeModel(store: LocalStore(baseDirectory: testDirectory()))
        await model.bootstrap()
        let allIDs = model.papers.map(\.id)
        model.papers.removeLast(allIDs.count - 2)
        let shown = model.papers.map(\.id)

        model.searchText = "  "
        await model.applySearch()
        #expect(model.papers.map(\.id) == shown)

        model.searchText = " Avery Lumen "
        await model.applySearch()
        #expect(model.papers.map(\.id) == ["small-models-long-contexts"])
        model.papers = []
        model.searchText = "Avery Lumen"
        await model.applySearch()
        #expect(model.papers.isEmpty)

        model.searchText = ""
        await model.applySearch()
        #expect(model.papers.map(\.id) == allIDs)
    }

    @Test func failedWritesDoNotPublishLocalChanges() async throws {
        let store = LocalStore(baseDirectory: testDirectory(), writeState: { _, _ in throw CocoaError(.fileWriteNoPermission) })
        let model = makeModel(store: store)
        await model.bootstrap()
        let paper = try #require(model.papers.first)
        let task = try #require(model.pendingTasks.first)

        await model.toggleSaved(paper)
        #expect(!model.isSaved(paper))
        #expect(model.toast?.style == .error)
        #expect(await model.toggleTask(task) == .failed("Couldn't update the task. Try again."))
        #expect(model.pendingTasks.contains { $0.id == task.id })
        #expect(await model.addLocalTask(title: "Unwritten", paperID: nil, paperTitle: nil, dueDate: nil) != nil)
        #expect(!model.tasks.contains { $0.title == "Unwritten" })
        #expect(await model.selectVenue("meridian-2026") == false)
        #expect(model.selectedVenueID == nil)
        #expect(model.toast?.style == .error)
    }

    private func makeModel(store: LocalStore) -> AppModel {
        AppModel(dependencies: AppDependencies(service: AltReviewServiceFactory.make(mode: .sample), localStore: store))
    }

    private func testDirectory() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("altreview-tests-\(UUID().uuidString)", isDirectory: true)
    }
}
