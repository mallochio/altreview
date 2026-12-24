import AltReviewKit
import Foundation
import Observation

/// The main-actor application state for altreview.
@MainActor
@Observable
final class AppModel {
    /// UserDefaults key storing the selected mode.
    static let modeKey = "altreview.mode.v1"
    /// The active data mode.
    private(set) var mode: AppMode
    /// Capability states for the active service.
    private(set) var capabilities: CapabilityMatrix?
    /// Papers currently loaded for the feed.
    var papers: [Paper] = []
    /// Whether the first feed load is in progress.
    var feedIsLoading = false
    /// Whether a pagination load is in progress.
    var feedIsLoadingMore = false
    /// A user-facing feed error message.
    var feedError: String?
    /// Cursor for the next feed page.
    var nextCursor: String?
    /// Total count reported by the service.
    var totalCount: Int?
    /// Whether the feed has completed at least one load.
    var feedHasLoaded = false
    /// The current search text.
    var searchText = ""
    /// The trimmed search text of the current or last successful feed reload; `nil` after a failed one.
    var appliedSearchText: String?
    /// The selected topic chip.
    var selectedTopic = "All"
    /// Whether the feed shows only saved papers.
    var savedOnly = false
    /// Venues available from the active service.
    var venues: [Venue] = []
    /// Whether venues are loading.
    var venuesAreLoading = false
    /// A user-facing venue error message.
    var venuesError: String?
    /// The venue selected to filter the feed.
    var selectedVenueID: String? { localState.selectedVenueID }
    /// Merged sample, local, and live tasks for the active mode.
    var tasks: [TaskItem] = []
    /// A user-facing task error message.
    var tasksError: String?
    /// Whether the active service is loading tasks.
    var tasksAreLoading = false
    /// The current transient toast.
    var toast: ToastMessage?
    /// The active service for the current mode.
    private(set) var service: any AltReviewService
    /// Local persisted state for the active mode.
    var localState = LocalState()
    /// Whether initial loading has run.
    private(set) var isBootstrapped = false
    /// The topics offered by the feed filter.
    let topics = ["All", "Efficiency", "Agents", "Retrieval", "HCI"]
    /// The dependency container.
    let dependencies: AppDependencies
    /// Cached papers keyed by identifier.
    var paperCache: [String: Paper] = [:]
    /// Reply counts from the latest discussion load, keyed by forum identifier.
    var replyCounts: [String: Int] = [:]
    /// Base tasks returned by the service for the active mode.
    var baseTasks: [TaskItem] = []
    /// Request token used to ignore stale feed responses.
    var feedRequestToken = UUID()
    /// Identifies the current mode session, including returns to a previous mode.
    private(set) var modeRevision = UUID()
    /// Whether the active namespace is being cleared.
    var isClearingData = false
    /// The latest pending schedule for each namespaced task.
    var pendingReminderRequests: [String: String] = [:]
    /// The active local state write, if any.
    private var localCommit: Task<Bool, Never>?
    /// Idempotency keys currently being confirmed.
    var inFlightConfirmations: Set<String> = []
    /// Task that dismisses the current toast.
    var toastDismissTask: Task<Void, Never>?
    /// The running fetch of uncached saved papers, which repeated Saved toggles join.
    var savedPapersLoad: Task<Void, Never>?

    /// Creates the model with device-backed dependencies.
    convenience init() {
        self.init(dependencies: AppDependencies())
    }

    /// Creates the model with injected dependencies.
    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        let stored = dependencies.defaults.string(forKey: Self.modeKey)
        let preferredMode = stored.flatMap(AppMode.init(rawValue:)) ?? .sample
        let initialService = dependencies.service ?? dependencies.makeService(mode: preferredMode)
        service = initialService
        mode = initialService.mode
    }

    /// Loads the initial mode data once.
    func bootstrap() async {
        guard !isBootstrapped else {
            return
        }
        isBootstrapped = true
        await loadActiveMode()
    }

    /// Reloads local state, capabilities, feed, venues, and tasks for the mode.
    func loadActiveMode() async {
        let revision = modeRevision
        let stored = await dependencies.localStore.load(mode: mode)
        guard revision == modeRevision else { return }
        localState = stored
        let matrix = await service.capabilities()
        guard revision == modeRevision else { return }
        capabilities = matrix
        await reloadFeed()
        guard revision == modeRevision else { return }
        await loadVenues()
        guard revision == modeRevision else { return }
        await loadTasks()
    }

    /// Switches between sample and live modes with separate state.
    func switchMode(to newMode: AppMode) async {
        await waitForLocalCommit()
        guard newMode != mode, !isClearingData else {
            return
        }
        mode = newMode
        dependencies.defaults.set(newMode.rawValue, forKey: Self.modeKey)
        service = dependencies.makeService(mode: newMode)
        resetForModeChange()
        await loadActiveMode()
    }

    /// Erases persisted data before invalidating the old session.
    func clearActiveNamespace() async throws -> LocalState {
        await waitForLocalCommit()
        guard inFlightConfirmations.isEmpty else { throw AltReviewError.duplicateRequest }
        let erased = try await dependencies.localStore.clear(mode: mode)
        if mode == .sample {
            service = dependencies.makeService(mode: .sample)
        }
        modeRevision = UUID()
        tasksAreLoading = false
        venuesAreLoading = false
        return erased
    }

    /// Shows a transient toast that dismisses automatically.
    func showToast(_ text: String, style: AppToastStyle = .info) {
        let message = ToastMessage(text: text, style: style)
        toast = message
        toastDismissTask?.cancel()
        toastDismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled, let self, toast?.id == message.id else {
                return
            }
            toast = nil
        }
    }

    /// Returns the capability state for a feature when loaded.
    func capabilityState(for feature: Feature) -> CapabilityState? {
        capabilities?.state(for: feature)
    }

    /// Returns whether a feature is fully supported in the active mode.
    func isSupported(_ feature: Feature) -> Bool {
        capabilities?.isSupported(feature) ?? false
    }

    /// Applies a local state change only after it has been saved successfully.
    func updateLocalState(_ change: (inout LocalState) -> Void) async -> Bool {
        let revision = modeRevision
        await waitForLocalCommit()
        guard revision == modeRevision, !isClearingData else { return false }
        var updated = localState
        change(&updated)
        return await beginLocalCommit(updated).value
    }

    /// Waits for disk writes without waiting for OS permission prompts.
    func waitForLocalCommit() async {
        while let localCommit { _ = await localCommit.value }
    }

    /// Starts a write after the caller has waited for any previous commit.
    func beginLocalCommit(_ updated: LocalState, afterCommit: @escaping () -> Void = {}) -> Task<Bool, Never> {
        let commit = Task {
            defer { localCommit = nil }
            do {
                try await dependencies.localStore.save(updated, mode: mode)
            } catch {
                return false
            }
            localState = updated
            afterCommit()
            return true
        }
        localCommit = commit
        return commit
    }

    /// Converts an error into a user-facing message.
    func message(for error: Error) -> String {
        if let altError = error as? AltReviewError {
            return altError.errorDescription ?? "Something went wrong."
        }
        return error.localizedDescription
    }

    /// Resets transient UI state when the mode changes.
    private func resetForModeChange() {
        modeRevision = UUID()
        feedRequestToken = UUID()
        savedPapersLoad?.cancel()
        savedPapersLoad = nil
        capabilities = nil
        papers = []
        paperCache = [:]
        replyCounts = [:]
        feedError = nil
        nextCursor = nil
        totalCount = nil
        feedHasLoaded = false
        searchText = ""
        appliedSearchText = nil
        selectedTopic = "All"
        savedOnly = false
        venues = []
        venuesError = nil
        tasks = []
        baseTasks = []
        tasksError = nil
        localState = LocalState()
        toast = nil
    }
}
