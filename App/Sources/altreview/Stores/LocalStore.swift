import AltReviewKit
import Foundation

/// Persists per-mode local state as JSON on the device.
actor LocalStore {
    /// Root directory containing one namespace per mode.
    private let baseDirectory: URL
    /// File operations for the namespace.
    private let fileManager: FileManager
    /// Shared encoder configured for ISO 8601 dates.
    private let encoder: JSONEncoder
    /// Shared decoder configured for ISO 8601 dates.
    private let decoder: JSONDecoder

    /// Creates a store rooted at the supplied directory or Application Support.
    init(baseDirectory: URL? = nil, fileManager: FileManager = .default) {
        let root = baseDirectory ?? Self.defaultBaseDirectory()
        self.baseDirectory = root
        self.fileManager = fileManager
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder = encoder
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    /// Loads state for a mode, returning an empty state when none exists.
    func load(mode: AppMode) -> LocalState {
        try? prepareDirectory(for: mode)
        let url = fileURL(for: mode)
        guard let data = try? Data(contentsOf: url) else {
            return LocalState()
        }
        return (try? decoder.decode(LocalState.self, from: data)) ?? LocalState()
    }

    /// Saves state for a mode into its own namespace.
    func save(_ state: LocalState, mode: AppMode) {
        let url = fileURL(for: mode)
        do {
            try prepareDirectory(for: mode)
            let data = try encoder.encode(state)
            try data.write(to: url, options: .atomic)
        } catch {
            return
        }
    }

    /// Returns the namespace directory for a mode.
    nonisolated func namespaceDirectory(for mode: AppMode) -> URL {
        baseDirectory.appendingPathComponent(mode.rawValue, isDirectory: true)
    }

    /// Creates the mode namespace and keeps its contents out of device backups.
    private func prepareDirectory(for mode: AppMode) throws {
        var directory = namespaceDirectory(for: mode)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try directory.setResourceValues(values)
    }

    /// Returns the on-device file for confirmed sample replies.
    nonisolated var sampleRepliesFile: URL {
        namespaceDirectory(for: .sample).appendingPathComponent("replies.json")
    }

    /// Erases the active namespace or reports a filesystem failure to the caller.
    func clear(mode: AppMode) throws {
        do {
            try fileManager.removeItem(at: namespaceDirectory(for: mode))
        } catch CocoaError.fileNoSuchFile {
            return
        }
    }

    /// Returns the state file location for a mode.
    private func fileURL(for mode: AppMode) -> URL {
        namespaceDirectory(for: mode).appendingPathComponent("state.json")
    }

    /// The default Application Support location for altreview data.
    private static func defaultBaseDirectory() -> URL {
        let manager = FileManager.default
        let support = manager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? manager.temporaryDirectory
        return support.appendingPathComponent("altreview", isDirectory: true)
    }
}
