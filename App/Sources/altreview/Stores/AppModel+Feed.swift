import AltReviewKit
import Foundation

extension AppModel {
    /// Papers shown by the feed for the active filters.
    var displayedPapers: [Paper] {
        guard savedOnly else { return papers }
        let saved = localState.savedPaperIDs.compactMap { paperCache[$0] }
        return makeQuery(cursor: nil).filterLocalPapers(saved)
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    /// The venue currently filtering the feed.
    var selectedVenue: Venue? {
        venues.first { $0.id == selectedVenueID }
    }

    /// Whether the active mode has any bookmarks, regardless of feed filters.
    var hasBookmarks: Bool { !localState.savedPaperIDs.isEmpty }

    /// Returns whether a paper is saved locally.
    func isSaved(_ paper: Paper) -> Bool {
        localState.savedPaperIDs.contains(paper.id)
    }

    /// Reloads the first feed page for the current query.
    func reloadFeed() async {
        let token = UUID()
        feedRequestToken = token
        feedIsLoading = true
        feedIsLoadingMore = false
        feedError = nil
        let query = makeQuery(cursor: nil)
        appliedSearchText = query.searchText ?? ""
        defer {
            if feedRequestToken == token { feedIsLoading = false }
        }
        do {
            let page = try await service.feed(query)
            guard feedRequestToken == token else { return }
            papers = page.items
            cache(page.items)
            nextCursor = page.nextCursor
            totalCount = page.totalCount
            feedHasLoaded = true
        } catch {
            guard feedRequestToken == token else { return }
            appliedSearchText = nil
            guard !(error is CancellationError) else { return }
            feedError = message(for: error)
            feedHasLoaded = true
        }
    }

    /// Loads the next feed page when a cursor is available.
    func loadMoreFeed() async {
        guard let cursor = nextCursor, !feedIsLoading, !feedIsLoadingMore else {
            return
        }
        let token = feedRequestToken
        feedIsLoadingMore = true
        do {
            let page = try await service.feed(makeQuery(cursor: cursor))
            guard feedRequestToken == token else {
                return
            }
            papers.append(contentsOf: page.items)
            cache(page.items)
            nextCursor = page.nextCursor
            totalCount = page.totalCount
            feedError = nil
            feedIsLoadingMore = false
        } catch {
            guard feedRequestToken == token else {
                return
            }
            feedError = message(for: error)
            feedIsLoadingMore = false
        }
    }

    /// Reloads the feed only when the search text differs from the one already applied.
    func applySearch() async {
        guard trimmedSearchText != appliedSearchText else {
            return
        }
        await reloadFeed()
    }

    /// Selects a topic chip and reloads the feed.
    func selectTopic(_ topic: String) async {
        selectedTopic = topic
        await reloadFeed()
    }

    /// Toggles the saved-only feed view.
    func setSavedOnly(_ enabled: Bool) async {
        savedOnly = enabled
        if enabled {
            await loadMissingSavedPapers()
        }
    }

    /// Clears search, topic, and venue filters, optionally keeping Saved selected.
    func clearFilters(keepSaved: Bool = false) async {
        searchText = ""
        selectedTopic = "All"
        if !keepSaved { savedOnly = false }
        if await !selectVenue(nil) { await reloadFeed() }
    }

    /// Selects a venue filter, persists it, and reloads the feed.
    @discardableResult
    func selectVenue(_ venueID: String?) async -> Bool {
        guard await updateLocalState({ $0.selectedVenueID = venueID }) else {
            showToast("Couldn't save the conference filter. Try again.", style: .error)
            return false
        }
        await reloadFeed()
        return true
    }

    /// Toggles the local bookmark for a paper.
    func toggleSaved(_ paper: Paper) async {
        paperCache[paper.id] = paper
        guard await updateLocalState({ state in
            if state.savedPaperIDs.remove(paper.id) == nil { state.savedPaperIDs.insert(paper.id) }
        }) else {
            showToast("Couldn't update saved papers. Try again.", style: .error)
            return
        }
        let saved = isSaved(paper)
        showToast(saved ? "Saved for later" : "Removed from saved", style: saved ? .success : .info)
    }

    /// Loads a paper by identifier, using the cache when possible.
    func loadPaper(id: String) async throws -> Paper {
        if let cached = paperCache[id] {
            return cached
        }
        let revision = modeRevision
        let paper = try await service.paper(id: id)
        guard revision == modeRevision else { throw CancellationError() }
        paperCache[paper.id] = paper
        return paper
    }

    /// Loads venues for the active service.
    func loadVenues() async {
        let revision = modeRevision
        venuesAreLoading = true
        venuesError = nil
        defer { if revision == modeRevision { venuesAreLoading = false } }
        do {
            let loaded = try await service.venues()
            guard revision == modeRevision else { return }
            venues = loaded
        } catch {
            guard revision == modeRevision else { return }
            venues = []
            venuesError = message(for: error)
        }
    }

    /// Builds a feed query for the current filters.
    private func makeQuery(cursor: String?) -> FeedQuery {
        FeedQuery(
            venueID: selectedVenueID,
            searchText: trimmedSearchText.isEmpty ? nil : trimmedSearchText,
            topic: selectedTopic == "All" ? nil : selectedTopic,
            limit: 20,
            cursor: cursor
        )
    }

    /// The search text without surrounding whitespace, as the feed query uses it.
    private var trimmedSearchText: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Stores loaded papers in the cache.
    private func cache(_ items: [Paper]) {
        for paper in items {
            paperCache[paper.id] = paper
        }
    }

    /// Fetches saved papers that are not cached yet in batches, joining a load that is already running.
    private func loadMissingSavedPapers() async {
        if let savedPapersLoad { return await savedPapersLoad.value }
        let revision = modeRevision
        let missing = localState.savedPaperIDs.filter { paperCache[$0] == nil }
        guard !missing.isEmpty else { return }
        let load = Task {
            let loaded = await (try? service.papers(ids: Array(missing))) ?? []
            guard revision == modeRevision else { return }
            cache(loaded)
        }
        savedPapersLoad = load
        await load.value
        if savedPapersLoad == load { savedPapersLoad = nil }
    }
}
