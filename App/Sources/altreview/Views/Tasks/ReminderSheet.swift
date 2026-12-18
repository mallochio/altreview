import AltReviewKit
import SwiftUI

/// Edits an on-device reminder and schedules a generic notification.
struct ReminderSheet: View {
    /// The task to remind the reader about.
    let task: TaskItem
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// Closes the sheet.
    @Environment(\.dismiss) private var dismiss
    /// The date being edited.
    @State private var date = ReminderDates.inThreeHours()
    /// The latest validation error.
    @State private var error: String?
    /// Whether an action is in progress.
    @State private var isWorking = false
    /// The generated calendar file ready to share.
    @State private var export: ICSExportSheet.Export?

    /// Whether an existing date is available to export or remove.
    private var hasReminder: Bool { model.reminderDate(for: task.id) != nil }

    /// The reminder editor.
    var body: some View {
        VStack(spacing: 0) {
            SheetHeaderView(title: hasReminder ? "Edit reminder" : "Set a reminder") { dismiss() }
            ScrollView { fields.padding(theme.layout.contentInset) }
        }
        .background(theme.palette.sheetBackground.ignoresSafeArea())
        .onAppear { date = model.reminderDate(for: task.id) ?? ReminderDates.inThreeHours() }
        .sheet(item: $export) { file in
            ICSExportSheet(url: file.url)
        }
    }

    /// The reminder context, time and actions.
    private var fields: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(SafeContent.plainText(task.title)).font(theme.typography.headline)
            if let paper = task.paperTitle {
                Text(SafeContent.plainText(paper)).font(theme.typography.subheadline)
            }
            presets
            DatePicker("Date", selection: $date, displayedComponents: .date).frame(minHeight: 48)
            DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute).frame(minHeight: 48)
            if let error { AppFieldError(message: error) }
            Text("This reminder stays on this device. Notifications say “altreview reminder” without paper or task details.")
                .font(theme.typography.footnote)
                .foregroundStyle(theme.palette.textSecondary)
            if let deadline = task.dueDate {
                Text("Calendar export uses the task deadline: \(deadline.formatted(date: .abbreviated, time: .shortened)).")
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.palette.textSecondary)
            }
            actions
        }
        .foregroundStyle(theme.palette.textPrimary)
    }

    /// Three presets that fill the editable date and time.
    private var presets: some View {
        ViewThatFits(in: .horizontal) {
            HStack { presetButtons }
            VStack(alignment: .leading) { presetButtons }
        }
    }

    /// Presets shared between compact and large-text layouts.
    @ViewBuilder
    private var presetButtons: some View {
        preset("In 3 hours") { ReminderDates.inThreeHours() }
        preset("Tomorrow, 9 AM") { ReminderDates.tomorrowAtNine() }
        preset("In 3 days") { ReminderDates.inThreeDays() }
    }

    /// A preset that evaluates its time when tapped.
    private func preset(_ title: String, date: @escaping () -> Date) -> some View {
        Button {
            self.date = date()
            error = nil
        } label: {
            Text(title).frame(minHeight: theme.layout.minTapTarget)
        }
        .buttonStyle(.bordered)
    }

    /// Save and existing-reminder actions.
    private var actions: some View {
        VStack(spacing: 10) {
            AppButton(title: hasReminder ? "Update reminder" : "Save reminder", isEnabled: !isWorking) {
                Task { await save() }
            }
            if hasReminder || task.dueDate != nil {
                AppButton(title: "Add to Calendar", style: .secondary, isEnabled: !isWorking) {
                    Task {
                        await perform {
                            await model.showCalendarResult(taskID: task.id)
                            dismiss()
                        }
                    }
                }
                AppButton(title: "Export .ics", style: .secondary, isEnabled: !isWorking) {
                    Task { await exportFile() }
                }
            }
            if hasReminder {
                AppButton(title: "Remove reminder", style: .destructive, isEnabled: !isWorking) {
                    Task { await remove() }
                }
            }
        }
    }

    /// Prepares the current task's private calendar file for sharing.
    private func exportFile() async {
        await perform {
            if let url = await model.exportICS(taskID: task.id) { export = .init(url: url) }
        }
    }

    /// Stores the selected time and announces its result.
    private func save() async {
        await perform {
            switch await model.setReminder(taskID: task.id, date: date) {
            case let .rejected(message):
                error = message
                AccessibilityNotification.Announcement(message).post()
            case .savedWithoutNotification:
                model.showToast("Reminder saved. Notifications are off in Settings.")
                dismiss()
            case .saved:
                model.showToast("Reminder saved on this device", style: .success)
                dismiss()
            }
        }
    }

    /// Removes the local time and cancels its notification.
    private func remove() async {
        await perform {
            guard await model.removeReminder(taskID: task.id) else {
                let message = "Couldn't remove the reminder. Try again."
                error = message
                AccessibilityNotification.Announcement(message).post()
                return
            }
            model.showToast("Reminder removed")
            dismiss()
        }
    }

    /// Keeps reminder actions from overlapping.
    private func perform(_ action: () async -> Void) async {
        guard !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        await action()
    }
}
