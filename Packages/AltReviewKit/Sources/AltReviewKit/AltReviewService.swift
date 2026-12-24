import Foundation

/// The public service interface consumed by the app.
public protocol AltReviewService: Sendable {
    /// The data mode of the service.
    var mode: AppMode { get }
    /// Returns the capability matrix for this service.
    func capabilities() async -> CapabilityMatrix
    /// Returns the feed or search results.
    func feed(_ query: FeedQuery) async throws -> Page<Paper>
    /// Returns one paper.
    func paper(id: String) async throws -> Paper
    /// Returns the readable papers among `ids` in no particular order, leaving out unknown, unreadable, or failed ones.
    func papers(ids: [String]) async throws -> [Paper]
    /// Returns threaded comments for a forum.
    func discussion(forumID: String, cursor: String?) async throws -> Page<CommentNode>
    /// Returns bounded, validated PDF bytes for a paper.
    func paperPDF(id: String) async throws -> Data
    /// Returns the available venues.
    func venues() async throws -> [Venue]
    /// Returns the submission form for a venue.
    func submissionForm(venueID: String) async throws -> VenueForm
    /// Returns the explicitly selectable reply audiences for a forum.
    func replyAudiences(forumID: String) async throws -> [WriteAudience]
    /// Returns pending and completed tasks.
    func tasks() async throws -> [TaskItem]
    /// Prepares a reply and returns a preview with confirmation data.
    func prepareReply(_ draft: ReplyDraft) async throws -> WritePreview
    /// Confirms a prepared reply.
    func confirmReply(_ preview: WritePreview) async throws -> WriteReceipt
    /// Prepares a submission and returns a preview with confirmation data.
    func prepareSubmission(_ draft: SubmissionDraft) async throws -> WritePreview
    /// Confirms a prepared submission.
    func confirmSubmission(_ preview: WritePreview) async throws -> WriteReceipt
    /// Prepares a task completion and returns a preview with confirmation data.
    func prepareTaskCompletion(taskID: String) async throws -> WritePreview
    /// Confirms a prepared task completion.
    func confirmTaskCompletion(_ preview: WritePreview) async throws -> WriteReceipt
}

public extension AltReviewService {
    /// Returns the first page of discussion comments.
    func discussion(forumID: String) async throws -> Page<CommentNode> {
        try await discussion(forumID: forumID, cursor: nil)
    }
}

/// Approval flags for live OpenReview behavior.
public struct ServiceConfiguration: Sendable, Equatable {
    /// Whether live reads are approved.
    public var liveReadsApproved: Bool
    /// Whether live writes are approved.
    public var liveWritesApproved: Bool
    /// Whether live task support is approved.
    public var liveTasksApproved: Bool
    /// Whether live attachment uploads are approved.
    public var attachmentUploadsApproved: Bool

    /// Creates a live service configuration.
    public init(
        liveReadsApproved: Bool = false,
        liveWritesApproved: Bool = false,
        liveTasksApproved: Bool = false,
        attachmentUploadsApproved: Bool = false
    ) {
        self.liveReadsApproved = liveReadsApproved
        self.liveWritesApproved = liveWritesApproved
        self.liveTasksApproved = liveTasksApproved
        self.attachmentUploadsApproved = attachmentUploadsApproved
    }

    /// The default configuration with all live approvals disabled.
    public static let disabledLive = ServiceConfiguration()
}

/// Creates the service for the selected mode.
public enum AltReviewServiceFactory {
    /// Creates a service for a mode and configuration.
    public static func make(
        mode: AppMode,
        configuration: ServiceConfiguration = .disabledLive,
        sampleRepliesFile: URL? = nil
    ) -> any AltReviewService {
        switch mode {
        case .sample:
            SampleAltReviewService(repliesFile: sampleRepliesFile)
        case .live:
            GatedLiveService(configuration: configuration)
        }
    }
}
