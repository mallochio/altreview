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

    /// Presets that fill the editable date and time.
    private var presets: some View {
        PresetButtonsLayout(spacing: 8) {
            preset("In 3 hours") { ReminderDates.inThreeHours() }
            preset("Tomorrow, 9 AM") { ReminderDates.tomorrowAtNine() }
            preset("In 3 days") { ReminderDates.inThreeDays() }
        }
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

/// Lays reminder presets out in a row when they fit and stacks them otherwise.
private struct PresetButtonsLayout: Layout {
    /// Space between preset buttons.
    let spacing: CGFloat

    /// The intrinsic size of each button.
    private func intrinsicSizes(of subviews: Subviews) -> [CGSize] {
        subviews.map { $0.sizeThatFits(.unspecified) }
    }

    /// The size of a single horizontal row.
    private func rowSize(_ sizes: [CGSize]) -> CGSize {
        let width = sizes.reduce(0) { $0 + $1.width } + spacing * CGFloat(max(0, sizes.count - 1))
        let height = sizes.map(\.height).max() ?? 0
        return CGSize(width: width, height: height)
    }

    /// The size of a vertical stack.
    private func columnSize(_ sizes: [CGSize]) -> CGSize {
        let width = sizes.map(\.width).max() ?? 0
        let height = sizes.reduce(0) { $0 + $1.height } + spacing * CGFloat(max(0, sizes.count - 1))
        return CGSize(width: width, height: height)
    }

    /// Chooses a row when it fits, otherwise stacks the buttons.
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let sizes = intrinsicSizes(of: subviews)
        let row = rowSize(sizes)
        let available = proposal.width ?? .infinity
        return row.width <= available
            ? CGSize(width: proposal.width ?? row.width, height: row.height)
            : columnSize(sizes)
    }

    /// Places the buttons in the layout chosen by ``sizeThatFits``.
    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        let sizes = intrinsicSizes(of: subviews)
        if rowSize(sizes).width <= bounds.width + 0.5 {
            placeHorizontally(subviews, sizes: sizes, in: bounds)
        } else {
            placeVertically(subviews, sizes: sizes, in: bounds)
        }
    }

    /// Lays the buttons out left to right.
    private func placeHorizontally(_ subviews: Subviews, sizes: [CGSize], in bounds: CGRect) {
        var originX = bounds.minX
        for (subview, size) in zip(subviews, sizes) {
            subview.place(at: CGPoint(x: originX, y: bounds.minY), proposal: ProposedViewSize(size))
            originX += size.width + spacing
        }
    }

    /// Lays the buttons out top to bottom.
    private func placeVertically(_ subviews: Subviews, sizes: [CGSize], in bounds: CGRect) {
        var originY = bounds.minY
        for (subview, size) in zip(subviews, sizes) {
            subview.place(at: CGPoint(x: bounds.minX, y: originY), proposal: ProposedViewSize(size))
            originY += size.height + spacing
        }
    }
}
