import AltReviewKit
import SwiftUI

/// Creates a local task with optional reading and due date.
struct AddTaskSheet: View {
    /// Papers available for linking.
    let paperOptions: [Paper]
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// Closes the sheet.
    @Environment(\.dismiss) private var dismiss
    /// The new title.
    @State private var title = ""
    /// The linked paper identifier.
    @State private var paperID: String?
    /// Whether to store a due date.
    @State private var includeDueDate = false
    /// The selected due time.
    @State private var dueDate = ReminderDates.inThreeDays()
    /// A validation error.
    @State private var error: String?
    /// Whether a save is in progress.
    @State private var isSaving = false

    /// The add-task form.
    var body: some View {
        VStack(spacing: 0) {
            SheetHeaderView(title: "Add task") { dismiss() }
            ScrollView { fields.padding(theme.layout.contentInset) }
        }
        .background(theme.palette.sheetBackground.ignoresSafeArea())
    }

    /// The fields and local save action.
    private var fields: some View {
        VStack(alignment: .leading, spacing: 16) {
            AppTextField(label: "Task title", isRequired: true, text: $title, maxLength: 120)
            Picker("Linked paper", selection: $paperID) {
                Text("No linked paper").tag(nil as String?)
                ForEach(paperOptions) { paper in
                    Text(SafeContent.plainText(paper.title)).tag(Optional(paper.id))
                }
            }
            .frame(minHeight: theme.layout.minTapTarget)
            Toggle("Add a due date", isOn: $includeDueDate)
                .frame(minHeight: theme.layout.minTapTarget)
            if includeDueDate {
                DatePicker("Due date", selection: $dueDate, in: Date()...)
                    .frame(minHeight: theme.layout.minTapTarget)
            }
            if let error {
                AppFieldError(message: error)
            }
            AppButton(title: "Add task", systemImage: "plus", isLoading: isSaving, isEnabled: !isSaving) {
                Task { await save() }
            }
        }
        .foregroundStyle(theme.palette.textPrimary)
    }

    /// Saves one task and announces validation failures.
    private func save() async {
        guard !isSaving else { return }
        isSaving = true
        defer { isSaving = false }
        let paper = paperOptions.first { $0.id == paperID }
        error = await model.addLocalTask(title: title, paperID: paper?.id, paperTitle: paper?.title, dueDate: includeDueDate ? dueDate : nil)
        if let error {
            AccessibilityNotification.Announcement(error).post()
        } else {
            model.showToast("Task added", style: .success)
            dismiss()
        }
    }
}
