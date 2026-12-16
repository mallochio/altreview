import AltReviewKit
import SwiftUI

/// Composes a reply with an explicit audience and preview step.
struct ReplyComposerView: View {
    /// The paper being discussed.
    let paper: Paper
    /// The parent comment identifier, if replying to a comment.
    let parentID: String?
    /// The parent author display name, if any.
    let parentAuthor: String?
    /// Called after a reply receipt is completed.
    let onConfirmed: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// Dismisses the composer.
    @Environment(\.dismiss) private var dismiss
    /// The reply body text.
    @State private var bodyText = ""
    /// The available reply audiences.
    @State private var audiences: [WriteAudience] = []
    /// The explicitly selected audience identifier.
    @State private var selectedAudienceID: String?
    /// Whether audiences are loading.
    @State private var isLoadingAudiences = true
    /// An audience loading error message.
    @State private var audienceError: String?
    /// Whether a preview is being prepared.
    @State private var isPreparing = false
    /// A preparation error message.
    @State private var errorMessage: String?
    /// An inline validation message.
    @State private var validationMessage: String?
    /// The prepared preview sheet item.
    @State private var preview: WritePreview?
    /// Whether the current draft has already been recorded.
    @State private var didConfirm = false

    /// The trimmed reply body.
    private var trimmedBody: String {
        bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The explicitly selected audience.
    private var selectedAudience: WriteAudience? {
        audiences.first { $0.identifier == selectedAudienceID }
    }

    /// The composer layout.
    var body: some View {
        VStack(spacing: 0) {
            SheetHeaderView(title: headerTitle) {
                dismiss()
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    contextCard
                    audienceSection
                    replyField
                    if let errorMessage {
                        ErrorBannerView(message: errorMessage)
                    }
                    if let validationMessage {
                        AppFieldError(message: validationMessage)
                    }
                }
                .padding(.horizontal, theme.layout.contentInset)
                .padding(.bottom, 24)
            }
            footer
        }
        .background(theme.palette.sheetBackground.ignoresSafeArea())
        .task {
            await loadAudiences()
        }
        .sheet(item: $preview, onDismiss: { if didConfirm { dismiss() } }, content: { preview in
            WriteConfirmationSheet(preview: preview, confirmAction: confirm)
                .environment(model)
                .theme(theme)
        })
        .onChange(of: errorMessage) { _, newValue in
            if let newValue {
                AccessibilityNotification.Announcement("Error: \(newValue)").post()
            }
        }
        .onChange(of: validationMessage) { _, newValue in
            if let newValue {
                AccessibilityNotification.Announcement("Error: \(newValue)").post()
            }
        }
    }

    /// Refreshes the thread on success before any receipt dismissal.
    private func confirm(_ preview: WritePreview) async throws -> WriteReceipt {
        let receipt = try await model.confirmReply(preview)
        didConfirm = true
        onConfirmed()
        return receipt
    }

    /// The sheet title based on the reply target.
    private var headerTitle: String {
        if let parentAuthor {
            return "Reply to \(SafeContent.plainText(parentAuthor))"
        }
        return "Write a reply"
    }

    /// The paper and parent context card.
    private var contextCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Paper")
                .font(theme.typography.meta)
                .foregroundStyle(theme.palette.textMuted)
                .textCase(.uppercase)
            Text(SafeContent.plainText(paper.title))
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.palette.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            if let parentAuthor {
                Text("Replying to \(SafeContent.plainText(parentAuthor))")
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.palette.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.layout.cardPadding)
        .background(
            theme.palette.surface,
            in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
        )
    }

    /// The explicit audience selector.
    private var audienceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            AppFieldHeader(
                label: "Audience",
                isRequired: true,
                helpText: "Choose who can read this reply. No audience is preselected."
            )
            if isLoadingAudiences {
                ProgressView()
                    .tint(theme.palette.accent)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .accessibilityLabel(Text("Loading audiences"))
            } else if let audienceError {
                ErrorBannerView(message: audienceError)
                AppButton(title: "Retry audiences", style: .secondary) {
                    Task {
                        await loadAudiences()
                    }
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(audiences, id: \.identifier) { audience in
                        audienceRow(audience)
                    }
                }
            }
        }
    }

    /// Renders one selectable audience row.
    private func audienceRow(_ audience: WriteAudience) -> some View {
        let isSelected = selectedAudienceID == audience.identifier
        return Button {
            selectedAudienceID = audience.identifier
            validationMessage = nil
        } label: {
            audienceLabel(audience, isSelected: isSelected)
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: theme.layout.minTapTarget, alignment: .leading)
                .background(
                    isSelected ? theme.palette.surfaceSecondary : theme.palette.surface,
                    in: RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous)
                        .stroke(isSelected ? theme.palette.accent : theme.palette.line, lineWidth: isSelected ? 2 : 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Audience: \(audience.displayName)"))
        .accessibilityHint(Text(audience.detail))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Displays the choice label and description beside the selection mark.
    private func audienceLabel(_ audience: WriteAudience, isSelected: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isSelected ? theme.palette.accentText : theme.palette.textMuted)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(SafeContent.plainText(audience.displayName))
                    .font(theme.typography.subheadline.weight(.semibold))
                    .foregroundStyle(theme.palette.textPrimary)
                Text(SafeContent.plainText(audience.detail))
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
        }
    }

    /// The reply body editor.
    private var replyField: some View {
        AppTextEditorField(
            label: "Reply",
            isRequired: true,
            helpText: "Plain text or simple Markdown. Links must be HTTPS.",
            text: $bodyText,
            errorMessage: nil,
            maxLength: 10000
        )
    }

    /// The preview button and mode note.
    private var footer: some View {
        VStack(spacing: 8) {
            Rectangle()
                .fill(theme.palette.line)
                .frame(height: 1)
            AppButton(
                title: "Preview reply",
                systemImage: "eye",
                isLoading: isPreparing,
                isEnabled: !isPreparing && !audiences.isEmpty
            ) {
                Task {
                    await preparePreview()
                }
            }
            Text(modeNote)
                .font(theme.typography.caption)
                .foregroundStyle(theme.palette.textMuted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, theme.layout.contentInset)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(theme.palette.sheetBackground)
    }

    /// The mode-specific note under the preview button.
    private var modeNote: String {
        if model.mode == .sample {
            return "Sample mode creates a local mock reply only. Nothing is sent to OpenReview."
        }
        return "Live replies require official authorization and explicit confirmation."
    }

    /// Loads selectable audiences for the forum.
    private func loadAudiences() async {
        isLoadingAudiences = true
        audienceError = nil
        do {
            audiences = try await model.replyAudiences(for: paper)
            isLoadingAudiences = false
        } catch {
            audiences = []
            audienceError = model.message(for: error)
            isLoadingAudiences = false
        }
    }

    /// Validates the draft and prepares a preview without sending anything.
    private func preparePreview() async {
        guard !didConfirm, !isPreparing else { return }
        errorMessage = nil
        let trimmed = trimmedBody
        if trimmed.isEmpty {
            validationMessage = "Write a reply before previewing."
            return
        }
        guard let audience = selectedAudience else {
            validationMessage = "Choose an audience before previewing."
            return
        }
        validationMessage = nil
        isPreparing = true
        defer { isPreparing = false }
        do {
            preview = try await model.prepareReply(
                paper: paper,
                parentID: parentID,
                body: trimmed,
                audience: audience
            )
        } catch {
            errorMessage = model.message(for: error)
        }
    }
}
