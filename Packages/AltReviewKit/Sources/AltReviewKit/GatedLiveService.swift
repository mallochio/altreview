import Foundation

/// The live-mode service that reports and enforces approval gates.
struct GatedLiveService: AltReviewService {
    /// The fixed live mode.
    let mode: AppMode = .live
    /// The approval configuration.
    let configuration: ServiceConfiguration

    /// Returns the live capability matrix for the configuration.
    func capabilities() async -> CapabilityMatrix {
        .live(configuration: configuration)
    }

    /// Returns the gated feed result.
    func feed(_: FeedQuery) async throws -> Page<Paper> {
        try require(.feed)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated paper result.
    func paper(id _: String) async throws -> Paper {
        try require(.paperReading)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated batch paper result.
    func papers(ids _: [String]) async throws -> [Paper] {
        try require(.paperReading)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated discussion result.
    func discussion(forumID _: String, cursor _: String?) async throws -> Page<CommentNode> {
        try require(.discussionReading)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated PDF result.
    func paperPDF(id _: String) async throws -> Data {
        try require(.paperPDF)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated venue list.
    func venues() async throws -> [Venue] {
        try require(.venueList)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated submission form.
    func submissionForm(venueID _: String) async throws -> VenueForm {
        try require(.submissionForm)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated reply audiences.
    func replyAudiences(forumID _: String) async throws -> [WriteAudience] {
        try require(.discussionReading)
        throw AltReviewError.unauthenticated
    }

    /// Always reports that live task sync is unsupported.
    func tasks() async throws -> [TaskItem] {
        throw AltReviewError.capabilityUnavailable(
            .liveTaskSync,
            .unsupported(reason: "OpenReview documents no task endpoint; tasks are a web UI concept.")
        )
    }

    /// Returns the gated reply preview result.
    func prepareReply(_: ReplyDraft) async throws -> WritePreview {
        try require(.reply)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated reply confirmation result.
    func confirmReply(_: WritePreview) async throws -> WriteReceipt {
        try require(.reply)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated submission preview result.
    func prepareSubmission(_: SubmissionDraft) async throws -> WritePreview {
        try require(.submission)
        try require(.attachments)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated submission confirmation result.
    func confirmSubmission(_: WritePreview) async throws -> WriteReceipt {
        try require(.submission)
        try require(.attachments)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated task completion preview result.
    func prepareTaskCompletion(taskID _: String) async throws -> WritePreview {
        try require(.taskCompletion)
        throw AltReviewError.unauthenticated
    }

    /// Returns the gated task completion confirmation result.
    func confirmTaskCompletion(_: WritePreview) async throws -> WriteReceipt {
        try require(.taskCompletion)
        throw AltReviewError.unauthenticated
    }

    /// Throws when a feature is not supported in the live configuration.
    private func require(_ feature: Feature) throws {
        let state = CapabilityMatrix.live(configuration: configuration).state(for: feature)
        guard case .supported = state else {
            throw AltReviewError.capabilityUnavailable(feature, state)
        }
    }
}
