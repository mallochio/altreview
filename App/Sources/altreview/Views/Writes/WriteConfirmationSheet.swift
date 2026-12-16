import AltReviewKit
import SwiftUI

/// Shows a write preview, requires explicit confirmation, and displays the receipt.
struct WriteConfirmationSheet: View {
    /// The prepared preview.
    let preview: WritePreview
    /// Confirms the preview against the service.
    let confirmAction: (WritePreview) async throws -> WriteReceipt
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// Dismisses the sheet.
    @Environment(\.dismiss) private var dismiss
    /// Whether the confirmation dialog is showing.
    @State private var showConfirmDialog = false
    /// Whether confirmation is in flight.
    @State private var isSubmitting = false
    /// The receipt after a successful confirmation.
    @State private var receipt: WriteReceipt?
    /// A confirmation error message.
    @State private var errorMessage: String?
    /// Whether a new preview is required before retrying.
    @State private var needsNewPreview = false

    /// The confirm button label.
    private var confirmButtonLabel: String {
        switch preview.kind {
        case .reply:
            preview.isMock ? "Confirm mock reply" : "Confirm reply"
        case .submission:
            preview.isMock ? "Confirm mock submission" : "Confirm and submit"
        case .taskCompletion:
            preview.isMock ? "Confirm mock completion" : "Confirm completion"
        }
    }

    /// The confirmation dialog message.
    private var confirmMessage: String {
        let audienceLine = "Audience: \(preview.audience.displayName) — \(preview.audience.detail)"
        if preview.isMock {
            return "\(audienceLine)\n\nSample mode: nothing will be sent to OpenReview."
        }
        return "\(audienceLine)\n\nThis will be sent to OpenReview after confirmation."
    }

    /// A human-readable kind label.
    private var kindLabel: String {
        switch preview.kind {
        case .reply: "reply"
        case .submission: "submission"
        case .taskCompletion: "task completion"
        }
    }

    /// Renders either the preview or the receipt.
    var body: some View {
        VStack(spacing: 0) {
            if let receipt {
                WriteReceiptView(receipt: receipt) { dismiss() }
            } else {
                previewView
            }
        }
        .background(theme.palette.sheetBackground.ignoresSafeArea())
        .interactiveDismissDisabled(isSubmitting)
        .confirmationDialog(
            preview.isMock ? "Confirm mock \(kindLabel)?" : "Confirm \(kindLabel)?",
            isPresented: $showConfirmDialog,
            titleVisibility: .visible
        ) {
            Button(confirmButtonLabel) {
                Task {
                    await confirm()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(confirmMessage)
        }
        .onChange(of: errorMessage) { _, newValue in
            if let newValue {
                AccessibilityNotification.Announcement("Error: \(newValue)").post()
            }
        }
    }

    /// The preview content and confirmation button.
    private var previewView: some View {
        VStack(spacing: 0) {
            SheetHeaderView(title: preview.title) {
                if !isSubmitting { dismiss() }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    modeBadge
                    Text(SafeContent.plainText(preview.summary))
                        .font(theme.typography.body)
                        .foregroundStyle(theme.palette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    destinationCard
                    audienceCard
                    if !preview.fields.isEmpty {
                        fieldsSection
                    }
                    if !preview.attachments.isEmpty {
                        attachmentsSection
                    }
                    if !preview.warnings.isEmpty {
                        warningsSection
                    }
                    Text("Preview expires \(preview.expiresAt.formatted(date: .abbreviated, time: .shortened)).")
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.palette.textMuted)
                    if let errorMessage {
                        ErrorBannerView(message: errorMessage)
                    }
                }
                .padding(.horizontal, theme.layout.contentInset)
                .padding(.bottom, 24)
            }
            TimelineView(.periodic(from: .now, by: 1)) { context in
                footer(isExpired: preview.expiresAt <= context.date)
            }
        }
    }

    /// The mock or live status badge.
    private var modeBadge: some View {
        Text(preview.isMock ? "Mock · nothing will be sent" : "Live OpenReview")
            .font(theme.typography.statusPill)
            .foregroundStyle(preview.isMock ? theme.palette.highlightForeground : theme.palette.accentForeground)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(preview.isMock ? theme.palette.highlight : theme.palette.accent, in: Capsule())
    }

    /// The destination card.
    private var destinationCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Destination")
                .font(theme.typography.meta)
                .foregroundStyle(theme.palette.textMuted)
                .textCase(.uppercase)
            Text(SafeContent.plainText(preview.destination))
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.palette.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.layout.cardPadding)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
    }

    /// The audience card repeated before confirmation.
    private var audienceCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Audience")
                .font(theme.typography.meta)
                .foregroundStyle(theme.palette.accentText)
                .textCase(.uppercase)
            Text(SafeContent.plainText(preview.audience.displayName))
                .font(theme.typography.headline)
                .foregroundStyle(theme.palette.textPrimary)
            Text(SafeContent.plainText(preview.audience.detail))
                .font(theme.typography.footnote)
                .foregroundStyle(theme.palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.layout.cardPadding)
        .background(theme.palette.surfaceSecondary, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                .stroke(theme.palette.accent, lineWidth: 1.5)
        }
    }

    /// The exact content fields shown before confirmation.
    private var fieldsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Content")
                .font(theme.typography.title)
                .foregroundStyle(theme.palette.textPrimary)
            ForEach(Array(preview.fields.enumerated()), id: \.offset) { _, field in
                VStack(alignment: .leading, spacing: 3) {
                    Text(SafeContent.plainText(field.label))
                        .font(theme.typography.meta)
                        .foregroundStyle(theme.palette.textMuted)
                        .textCase(.uppercase)
                    Text(verbatim: SafeContent.literalText(field.value))
                        .font(theme.typography.body)
                        .foregroundStyle(theme.palette.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
            }
        }
    }

    /// The attachment names, types, and sizes.
    private var attachmentsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Attachments")
                .font(theme.typography.title)
                .foregroundStyle(theme.palette.textPrimary)
            ForEach(Array(preview.attachments.enumerated()), id: \.offset) { _, attachment in
                AttachmentRowView(
                    name: SafeContent.literalText(attachment.name),
                    detail: attachmentDetail(attachment)
                )
            }
        }
    }

    /// Identifies the selected slot as well as the file type and size.
    private func attachmentDetail(_ attachment: PreviewAttachment) -> String {
        let size = ByteCountFormatter.string(fromByteCount: Int64(attachment.byteCount), countStyle: .file)
        return [attachment.requirementLabel, attachment.contentType, size].compactMap(\.self)
            .map { SafeContent.literalText($0) }.joined(separator: " · ")
    }

    /// Warnings shown before confirmation.
    private var warningsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(preview.warnings.enumerated()), id: \.offset) { _, warning in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(theme.palette.danger)
                        .accessibilityHidden(true)
                    Text(SafeContent.plainText(warning))
                        .font(theme.typography.footnote)
                        .foregroundStyle(theme.palette.danger)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// The confirm or close footer.
    private func footer(isExpired: Bool) -> some View {
        VStack(spacing: 8) {
            Rectangle()
                .fill(theme.palette.line)
                .frame(height: 1)
            if needsNewPreview || isExpired, !isSubmitting {
                AppButton(title: "Close and prepare again", style: .secondary) {
                    dismiss()
                }
            } else {
                AppButton(
                    title: confirmButtonLabel,
                    systemImage: "checkmark.seal",
                    isLoading: isSubmitting,
                    isEnabled: !isSubmitting
                ) {
                    if canConfirm() { showConfirmDialog = true }
                }
            }
            Text(preview.isMock ? "Sample mode: confirmation creates a local mock receipt only." : "Confirmation sends the action to OpenReview.")
                .font(theme.typography.caption)
                .foregroundStyle(theme.palette.textMuted)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, theme.layout.contentInset)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(theme.palette.sheetBackground)
    }

    /// Confirms the preview once, blocking duplicate taps and preserving errors.
    private func confirm() async {
        guard canConfirm() else { return }
        isSubmitting = true
        defer { isSubmitting = false }
        errorMessage = nil
        do {
            receipt = try await confirmAction(preview)
        } catch {
            errorMessage = model.message(for: error)
            let failure = error as? AltReviewError
            needsNewPreview = failure == .confirmationInvalid || failure == .previewExpired
        }
    }

    /// Rechecks expiry immediately before either confirmation step.
    private func canConfirm() -> Bool {
        guard !isSubmitting, !needsNewPreview else { return false }
        guard preview.expiresAt <= .now else { return true }
        needsNewPreview = true
        errorMessage = model.message(for: AltReviewError.previewExpired)
        return false
    }
}
