import AltReviewKit
import SwiftUI

/// The private paper reading screen with safe content and next-step actions.
struct PaperReaderView: View {
    /// The paper being read.
    let paper: Paper
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Whether the reminder sheet is showing.
    @State private var showReminderSheet = false
    /// Whether the PDF sheet is showing.
    @State private var showPDFSheet = false
    /// Validated PDF bytes for the sheet.
    @State private var pdfData: Data?
    /// Whether the PDF is loading.
    @State private var isLoadingPDF = false
    /// A PDF loading error message.
    @State private var pdfError: String?
    /// The discussion comment count when loaded.
    @State private var discussionCount: Int?
    /// A pending live task completion preview.
    @State private var pendingTaskPreview: WritePreview?
    /// A capability gate message.
    @State private var gateMessage: String?
    /// Whether the gate alert is showing.
    @State private var showGateAlert = false

    /// The task linked to this paper, if any.
    private var linkedTask: TaskItem? {
        model.tasks.first { $0.paperID == paper.id }
    }

    /// The topic label for the paper.
    private var topicLabel: String {
        paper.editorial?.topic ?? paper.keywords.first ?? "Paper"
    }

    /// The metadata line shown under the title.
    private var metaLine: String {
        let minutes = AppPaperPresentation.readingMinutes(for: paper)
        let venue = SafeContent.plainText(paper.venue)
        return venue.isEmpty ? "\(minutes) min read" : "\(venue) · \(minutes) min read"
    }

    /// The reader content.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.layout.sectionSpacing) {
                metaBlock
                Text(SafeContent.plainText(paper.title))
                    .font(theme.typography.readTitle)
                    .foregroundStyle(theme.palette.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(AppPaperPresentation.authors(paper))
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let gist = paper.editorial?.gist {
                    GistCardView(gist: gist)
                }
                AbstractSectionView(paper: paper)
                if let points = paper.editorial?.keyPoints, !points.isEmpty {
                    AppKeyPointsCard(points: points)
                }
                nextStepSection
                pdfSection
                discussionLink
                Text("Independent reader for OpenReview. Not affiliated with or endorsed by OpenReview.")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, theme.layout.readInset)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
        .textSelection(.enabled)
        .background(theme.palette.background)
        .navigationTitle("Reading")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AppIconButton(
                    systemImage: model.isSaved(paper) ? "bookmark.fill" : "bookmark",
                    accessibilityLabel: model.isSaved(paper) ? "Remove from saved" : "Save for later",
                    isActive: model.isSaved(paper)
                ) {
                    Task {
                        await model.toggleSaved(paper)
                    }
                }
            }
        }
        .task {
            await loadDiscussionCount()
        }
        .sheet(isPresented: $showReminderSheet) {
            if let task = linkedTask {
                ReminderSheet(task: task)
                    .environment(model)
                    .theme(theme)
            }
        }
        .sheet(isPresented: $showPDFSheet) {
            PDFReaderSheet(title: paper.title, data: pdfData ?? Data())
                .environment(model)
                .theme(theme)
        }
        .sheet(item: $pendingTaskPreview) { preview in
            WriteConfirmationSheet(
                preview: preview,
                confirmAction: { try await model.confirmTaskCompletion($0) },
                onComplete: { _ in
                    Task {
                        await model.loadTasks()
                    }
                }
            )
            .environment(model)
            .theme(theme)
        }
        .alert("Unavailable", isPresented: $showGateAlert, presenting: gateMessage) { _ in
            Button("OK", role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    /// The topic badge and metadata line.
    private var metaBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(topicLabel)
                    .font(theme.typography.statusPill)
                    .foregroundStyle(theme.palette.accentText)
                    .textCase(.uppercase)
                AppModeBadge(mode: model.mode, compact: true)
            }
            Text(metaLine)
                .font(theme.typography.meta)
                .foregroundStyle(theme.palette.textMuted)
        }
    }

    /// The next-step card or an add-task prompt.
    @ViewBuilder
    private var nextStepSection: some View {
        if let task = linkedTask {
            AppNextStepCard(
                task: task,
                isCompleted: task.isCompleted,
                reminderDate: model.reminderDate(for: task.id),
                onToggleComplete: {
                    Task {
                        await handleTaskToggle(task)
                    }
                },
                onSetReminder: {
                    showReminderSheet = true
                },
                onAddToCalendar: {
                    Task {
                        await addToCalendar(taskID: task.id)
                    }
                }
            )
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text("Next step")
                    .font(theme.typography.meta)
                    .foregroundStyle(theme.palette.accentText)
                    .textCase(.uppercase)
                Text("Track this paper with a private local task and reminder.")
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.palette.textSecondary)
                AppButton(title: "Add task for this paper", systemImage: "plus", style: .secondary) {
                    Task {
                        await addTaskForPaper()
                    }
                }
            }
            .padding(theme.layout.cardPadding)
            .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                    .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
            }
        }
    }

    /// The PDF action or capability note.
    @ViewBuilder
    private var pdfSection: some View {
        if paper.pdfAvailable {
            if model.isSupported(.paperPDF) {
                VStack(alignment: .leading, spacing: 8) {
                    AppButton(
                        title: "Open PDF",
                        systemImage: "doc.richtext",
                        style: .secondary,
                        isLoading: isLoadingPDF
                    ) {
                        Task {
                            await loadPDF()
                        }
                    }
                    if let pdfError {
                        AppFieldError(message: pdfError)
                    }
                }
            } else if let state = model.capabilityState(for: .paperPDF) {
                Text("PDF reading unavailable: \(CapabilityText.description(for: state))")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.textMuted)
            }
        }
    }

    /// The discussion navigation card.
    private var discussionLink: some View {
        NavigationLink(value: ReadRoute.discussion(paper)) {
            HStack(spacing: 12) {
                Image(systemName: "bubble.left.and.bubble.right")
                    .foregroundStyle(theme.palette.accentText)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Discussion")
                        .font(theme.typography.headline)
                        .foregroundStyle(theme.palette.textPrimary)
                    Text(discussionCount.map { "\($0) replies" } ?? "Open threaded replies")
                        .font(theme.typography.footnote)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(theme.palette.textMuted)
                    .accessibilityHidden(true)
            }
            .padding(theme.layout.cardPadding)
            .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                    .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Open discussion"))
    }

    /// Loads the discussion count for the paper.
    private func loadDiscussionCount() async {
        if let page = try? await model.discussion(for: paper) {
            discussionCount = Self.countComments(page.items)
        }
    }

    /// Counts comments recursively.
    private static func countComments(_ nodes: [CommentNode]) -> Int {
        nodes.reduce(0) { total, node in
            total + 1 + countComments(node.replies)
        }
    }

    /// Completes a local task or opens a live completion preview.
    private func handleTaskToggle(_ task: TaskItem) async {
        let result = await model.toggleTask(task)
        switch result {
        case .updated:
            break
        case let .needsConfirmation(preview):
            pendingTaskPreview = preview
        case let .unavailable(state):
            gateMessage = CapabilityText.description(for: state)
            showGateAlert = true
        case let .failed(message):
            model.showToast(message, style: .error)
        }
    }

    /// Adds a local task for this paper.
    private func addTaskForPaper() async {
        let shortTitle = String(SafeContent.plainText(paper.title).prefix(60))
        let error = await model.addLocalTask(
            title: "Read: \(shortTitle)",
            paperID: paper.id,
            paperTitle: paper.title,
            dueDate: nil
        )
        if let error {
            model.showToast(error, style: .error)
        } else {
            model.showToast("Task added", style: .success)
        }
    }

    /// Exports the linked task's reminder to the system calendar.
    private func addToCalendar(taskID: String) async {
        guard let outcome = await model.exportCalendar(taskID: taskID) else {
            model.showToast("Set a reminder first")
            return
        }
        switch outcome {
        case .saved:
            model.showToast("Added to Calendar", style: .success)
        case .permissionDenied:
            model.showToast("Calendar access is off", style: .error)
        case let .failed(message):
            model.showToast(message, style: .error)
        }
    }

    /// Loads and validates the paper PDF before presenting it.
    private func loadPDF() async {
        guard !isLoadingPDF else {
            return
        }
        isLoadingPDF = true
        pdfError = nil
        do {
            let data = try await model.paperPDF(for: paper)
            guard data.count <= PDFValidation.maxBytes else {
                throw AltReviewError.payloadTooLarge(limitBytes: PDFValidation.maxBytes)
            }
            guard PDFValidation.isPDF(data) else {
                throw AltReviewError.unsupportedContentType("application/pdf")
            }
            pdfData = data
            showPDFSheet = true
        } catch {
            pdfError = model.message(for: error)
        }
        isLoadingPDF = false
    }
}
