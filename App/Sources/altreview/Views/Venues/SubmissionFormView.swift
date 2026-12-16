import AltReviewKit
import SwiftUI

/// Loads a venue form and keeps a draft in memory until the flow ends.
struct SubmissionFormView: View {
    /// The target venue.
    let venue: Venue
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// Returns to the venue after a completed submission.
    @Environment(\.dismiss) private var dismiss
    /// The loaded venue-specific form.
    @State private var form: VenueForm?
    /// The in-memory draft fields.
    @State private var values: [String: FieldValue] = [:]
    /// Attachments keyed by venue requirement.
    @State private var files: [String: [DraftAttachment]] = [:]
    /// The preview that requires confirmation.
    @State private var preview: WritePreview?
    /// A load failure.
    @State private var loadError: String?
    /// An inline validation error.
    @State private var validationError: String?
    /// Whether a preview request is in flight.
    @State private var preparing = false
    /// Prevents another submission after a receipt.
    @State private var submitted = false

    /// Explains why the form can't be opened in Live mode.
    private var gate: CapabilityState? {
        guard model.mode == .live else { return nil }
        for feature in [Feature.submission, .submissionForm] where !model.isSupported(feature) {
            return model.capabilityState(for: feature) ?? .requiresOfficialApproval(reason: "Live submission is not enabled.")
        }
        return nil
    }

    /// The form and its explicit confirmation sheet.
    var body: some View {
        ScrollView { content.padding(theme.layout.contentInset) }
            .background(theme.palette.background.ignoresSafeArea())
            .navigationTitle("Submit paper")
            .navigationBarTitleDisplayMode(.inline)
            .task { await load() }
            .sheet(item: $preview, onDismiss: finishIfSubmitted) { value in
                WriteConfirmationSheet(preview: value, confirmAction: confirm) { _ in
                    submitted = true
                }
            }
    }

    /// Renders loading, gated, retryable, or editable states.
    @ViewBuilder
    private var content: some View {
        if let gate {
            GateStateView(title: "Submission unavailable", state: gate)
        } else if let form {
            fields(form)
        } else if let loadError {
            ErrorStateView(title: "Couldn't load the submission form", message: loadError) {
                Task { await load() }
            }
        } else {
            LoadingStateView(label: "Loading submission form")
        }
    }

    /// The venue-specific form, attachments and local preview action.
    private func fields(_ form: VenueForm) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            AppModeBadge(mode: model.mode)
            Text(SafeContent.plainText(venue.name)).font(theme.typography.title).accessibilityAddTraits(.isHeader)
            Text(SafeContent.plainText(form.instructions))
            if let date = venue.submissionDeadline {
                Text("Deadline: \(date.formatted(date: .abbreviated, time: .shortened))")
            }
            ForEach(form.fields) { field in
                SubmissionField(field: field, value: $values[field.id])
            }
            ForEach(form.attachments) { requirement in
                SubmissionAttachments(
                    requirement: requirement,
                    files: Binding(get: { files[requirement.id, default: []] }, set: { files[requirement.id] = $0 })
                )
            }
            if let validationError { AppFieldError(message: validationError) }
            AppButton(title: submitted ? "Submission recorded" : "Preview submission", isLoading: preparing, isEnabled: !preparing && !submitted) {
                Task { await prepare(form) }
            }
        }
        .font(theme.typography.body)
        .foregroundStyle(theme.palette.textPrimary)
    }

    /// Loads the form without replacing a draft already in progress.
    private func load() async {
        guard gate == nil, form == nil else { return }
        loadError = nil
        do {
            form = try await model.submissionForm(for: venue)
        } catch {
            loadError = model.message(for: error)
        }
    }

    /// Validates the draft through the active service without sending anything.
    private func prepare(_ form: VenueForm) async {
        guard gate == nil, !preparing, !submitted else { return }
        preparing = true
        defer { preparing = false }
        validationError = nil
        let attachments = form.attachments.flatMap { files[$0.id, default: []] }
        let draft = SubmissionDraft(venueID: venue.id, values: values, attachments: attachments)
        do {
            preview = try await model.prepareSubmission(draft)
        } catch {
            let message = model.message(for: error)
            validationError = message
            AccessibilityNotification.Announcement(message).post()
        }
    }

    /// Records completion even if the reader swipes the receipt away.
    private func confirm(_ value: WritePreview) async throws -> WriteReceipt {
        let receipt = try await model.confirmSubmission(value)
        submitted = true
        return receipt
    }

    /// Exits after a receipt but preserves the draft on preview cancellation.
    private func finishIfSubmitted() {
        if submitted { dismiss() }
    }
}
