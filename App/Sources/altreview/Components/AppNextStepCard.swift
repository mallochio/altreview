import AltReviewKit
import SwiftUI

/// Links a paper to its task and reminder in the reader.
struct AppNextStepCard: View {
    /// The linked task, if any.
    let task: TaskItem?
    /// Whether the task is completed.
    let isCompleted: Bool
    /// The reminder date, if set.
    let reminderDate: Date?
    /// Toggles task completion.
    let onToggleComplete: () -> Void
    /// Opens the reminder sheet.
    let onSetReminder: () -> Void
    /// Exports the reminder to the calendar when available.
    let onAddToCalendar: (() -> Void)?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the next-step card.
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Next step")
                .font(theme.typography.meta)
                .foregroundStyle(theme.palette.accentText)
                .textCase(.uppercase)
            if let task {
                taskHeader(task)
                reminderBlock(for: task)
            } else {
                Text("No task is linked to this paper yet. Add one from the Tasks tab to track a reminder.")
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.palette.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(theme.layout.cardPadding)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
        }
    }

    /// Renders the linked task title and completion checkbox.
    private func taskHeader(_ task: TaskItem) -> some View {
        HStack(alignment: .top, spacing: 6) {
            AppCheckbox(
                isChecked: isCompleted,
                accessibilityLabel: isCompleted ? "Reopen \(task.title)" : "Complete \(task.title)",
                action: onToggleComplete
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(SafeContent.plainText(task.title))
                    .font(theme.typography.headline)
                    .foregroundStyle(theme.palette.textPrimary)
                    .strikethrough(isCompleted)
                    .fixedSize(horizontal: false, vertical: true)
                if let paperTitle = task.paperTitle {
                    Text(SafeContent.plainText(paperTitle))
                        .font(theme.typography.footnote)
                        .foregroundStyle(theme.palette.textSecondary)
                        .lineLimit(2)
                }
            }
        }
    }

    /// Renders the reminder state and actions.
    @ViewBuilder
    private func reminderBlock(for task: TaskItem) -> some View {
        if let reminderDate {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .foregroundStyle(theme.palette.accentText)
                        .accessibilityHidden(true)
                    Text(reminderDate.formatted(date: .abbreviated, time: .shortened))
                        .font(theme.typography.subheadline)
                        .foregroundStyle(theme.palette.textPrimary)
                    Spacer(minLength: 4)
                    CountdownChip(date: reminderDate)
                }
                if let deadline = task.dueDate, deadline != reminderDate {
                    Text("Calendar deadline: \(deadline.formatted(date: .abbreviated, time: .shortened))")
                        .font(theme.typography.footnote)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                HStack(spacing: 8) {
                    AppButton(title: "Edit", systemImage: "pencil", style: .secondary, action: onSetReminder)
                    if let onAddToCalendar {
                        AppButton(title: "Add to Calendar", systemImage: "calendar.badge.plus", style: .secondary, action: onAddToCalendar)
                    }
                }
            }
            .padding(12)
            .background(theme.palette.surfaceSecondary, in: RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous))
        } else {
            AppButton(title: "Set a reminder", systemImage: "bell", style: .secondary, action: onSetReminder)
        }
    }
}
