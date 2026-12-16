import AltReviewKit
import Foundation

extension AppModel {
    /// Papers shown by the feed for the active filters.
    var displayedPapers: [Paper] {
        if savedOnly {
            return savedPapers
        }
        return papers
    }

    /// Saved papers sorted by title.
    var savedPapers: [Paper] {
        localState.savedPaperIDs.compactMap { paperCache[$0] }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    /// The venue currently filtering the feed.
    var selectedVenue: Venue? {
        venues.first { $0.id == selectedVenueID }
    }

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
        defer {
            if feedRequestToken == token { feedIsLoading = false }
        }
        do {
            let page = try await service.feed(query)
            guard feedRequestToken == token else {
                return
            }
            papers = page.items
            cache(page.items)
            nextCursor = page.nextCursor
            totalCount = page.totalCount
            feedHasLoaded = true
        } catch is CancellationError {
            return
        } catch {
            guard feedRequestToken == token else {
                return
            }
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
            feedIsLoadingMore = false
        } catch {
            guard feedRequestToken == token else {
                return
            }
            feedError = message(for: error)
            feedIsLoadingMore = false
        }
    }

    /// Applies the current search text and filters.
    func applySearch() async {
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

    /// Clears search, topic, venue, and saved filters.
    func clearFilters() async {
        searchText = ""
        selectedTopic = "All"
        savedOnly = false
        await selectVenue(nil)
    }

    /// Selects a venue filter, persists it, and reloads the feed.
    func selectVenue(_ venueID: String?) async {
        selectedVenueID = venueID
        localState.selectedVenueID = venueID
        await persist()
        await reloadFeed()
    }

    /// Toggles the local bookmark for a paper.
    func toggleSaved(_ paper: Paper) async {
        paperCache[paper.id] = paper
        if localState.savedPaperIDs.contains(paper.id) {
            localState.savedPaperIDs.remove(paper.id)
            showToast("Removed from saved")
        } else {
            localState.savedPaperIDs.insert(paper.id)
            showToast("Saved for later", style: .success)
        }
        await persist()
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
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return FeedQuery(
            venueID: selectedVenueID,
            searchText: trimmed.isEmpty ? nil : trimmed,
            topic: selectedTopic == "All" ? nil : selectedTopic,
            limit: 20,
            cursor: cursor
        )
    }

    /// Stores loaded papers in the cache.
    private func cache(_ items: [Paper]) {
        for paper in items {
            paperCache[paper.id] = paper
        }
    }

    /// Fetches saved papers that are not cached yet.
    private func loadMissingSavedPapers() async {
        let revision = modeRevision
        for id in localState.savedPaperIDs where paperCache[id] == nil {
            guard revision == modeRevision else { return }
            _ = try? await loadPaper(id: id)
        }
    }
}
