/// The data mode selected by the user.
public enum AppMode: String, CaseIterable, Codable, Sendable {
    /// Synthetic fixtures only; no network traffic.
    case sample
    /// Official OpenReview data only when approved and configured.
    case live
}

/// A product capability reported by the data layer.
public enum Feature: String, CaseIterable, Codable, Sendable, Hashable {
    /// The OpenReview front feed.
    case feed
    /// Paper search over the feed.
    case search
    /// Safe paper metadata reading.
    case paperReading
    /// Bounded PDF download and validation.
    case paperPDF
    /// Threaded discussion reading.
    case discussionReading
    /// Writing a threaded reply.
    case reply
    /// Listing pending tasks.
    case taskList
    /// Completing a task.
    case taskCompletion
    /// Synchronizing live task assignments.
    case liveTaskSync
    /// Local deadline notifications.
    case notifications
    /// Local calendar export.
    case calendarExport
    /// Conference and venue selection.
    case venueList
    /// Venue-specific submission forms.
    case submissionForm
    /// Paper submissions.
    case submission
    /// Submission and paper attachment handling.
    case attachments
}

/// The availability state of a feature.
public enum CapabilityState: Equatable, Sendable {
    /// The feature is available in the current mode.
    case supported
    /// The feature is limited to on-device behavior.
    case localOnly(note: String)
    /// The feature requires official approval or authorization.
    case requiresOfficialApproval(reason: String)
    /// The feature is not supported by the official API.
    case unsupported(reason: String)
}

/// A feature paired with its availability state.
public struct Capability: Equatable, Sendable {
    /// The feature described by this capability.
    public let feature: Feature
    /// The availability state of the feature.
    public let state: CapabilityState

    /// Creates a capability entry.
    public init(feature: Feature, state: CapabilityState) {
        self.feature = feature
        self.state = state
    }
}

/// The complete capability matrix for a service instance.
public struct CapabilityMatrix: Equatable, Sendable {
    /// Capability entries keyed by feature.
    public let capabilities: [Feature: Capability]

    /// Creates a capability matrix.
    public init(capabilities: [Feature: Capability]) {
        self.capabilities = capabilities
    }

    /// Returns the state for a feature.
    public func state(for feature: Feature) -> CapabilityState {
        capabilities[feature]?.state ?? .unsupported(reason: "Capability is not declared.")
    }

    /// Returns whether a feature is fully supported.
    public func isSupported(_ feature: Feature) -> Bool {
        if case .supported = state(for: feature) {
            return true
        }
        return false
    }
}

extension CapabilityMatrix {
    /// The capability matrix for sample mode.
    static let sample: CapabilityMatrix = {
        var entries: [Feature: Capability] = [:]
        for feature in Feature.allCases {
            let state: CapabilityState = feature == .liveTaskSync
                ? .unsupported(reason: "OpenReview documents no task endpoint; tasks are a web UI concept.")
                : .supported
            entries[feature] = Capability(feature: feature, state: state)
        }
        return CapabilityMatrix(capabilities: entries)
    }()

    /// Builds the capability matrix for live mode.
    static func live(configuration: ServiceConfiguration) -> CapabilityMatrix {
        var entries: [Feature: Capability] = [:]
        for feature in Feature.allCases {
            entries[feature] = Capability(
                feature: feature,
                state: liveState(for: feature, configuration: configuration)
            )
        }
        return CapabilityMatrix(capabilities: entries)
    }

    /// Resolves one live feature state.
    private static func liveState(
        for feature: Feature,
        configuration: ServiceConfiguration
    ) -> CapabilityState {
        switch feature {
        case .feed, .search, .paperReading, .paperPDF, .discussionReading, .venueList, .submissionForm:
            return configuration.liveReadsApproved
                ? .supported
                : .requiresOfficialApproval(reason: "Live OpenReview reads require written official approval and a signed-in session.")
        case .reply, .submission, .taskCompletion:
            return configuration.liveWritesApproved
                ? .supported
                : .requiresOfficialApproval(reason: "Live OpenReview writes require written official approval and explicit confirmation.")
        case .attachments:
            return configuration.attachmentUploadsApproved
                ? .supported
                : .requiresOfficialApproval(reason: "Live attachment uploads require written official approval.")
        case .taskList:
            if configuration.liveTasksApproved {
                return .unsupported(reason: "OpenReview documents no task endpoint.")
            }
            return .requiresOfficialApproval(reason: "Live task sync requires official task support and approval.")
        case .liveTaskSync:
            return .unsupported(reason: "OpenReview documents no task endpoint; tasks are a web UI concept.")
        case .notifications, .calendarExport:
            return .localOnly(note: "On-device only with generic content; no remote push.")
        }
    }
}
