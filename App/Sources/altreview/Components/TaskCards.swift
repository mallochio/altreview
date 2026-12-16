import AltReviewKit
import SwiftUI

/// A live-updating countdown chip for a reminder date.
struct CountdownChip: View {
    /// The reminder date.
    let date: Date
    /// The active theme.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The chip background color for the active theme.
    private var background: Color {
        switch theme {
        case .margin: theme.palette.highlight
        case .nocturne: theme.palette.background
        case .tempo: theme.palette.surface
        }
    }

    /// The chip text color for the active theme.
    private var foreground: Color {
        switch theme {
        case .margin: theme.palette.highlightForeground
        case .nocturne, .tempo: theme.palette.textPrimary
        }
    }

    /// Renders the countdown and refreshes it periodically.
    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            let label = ReminderDates.countdown(to: date, now: context.date)
            Text(label)
                .font(theme.typography.countdownTime)
                .foregroundStyle(foreground)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(background, in: Capsule())
                .contentTransition(theme.motion.numericTransition(reduceMotion: reduceMotion))
                .animation(theme.motion.numericAnimation(reduceMotion: reduceMotion), value: label)
                .accessibilityLabel(Text(ReminderDates.accessibleCountdown(to: date, now: context.date)))
        }
    }
}

/// An upcoming reminder card shown above the task list.
struct AppUpcomingReminderCard: View {
    /// The task title.
    let taskTitle: String
    /// The optional linked paper title.
    let paperTitle: String?
    /// The reminder date.
    let reminderDate: Date
    /// The task deadline used for calendar export when known.
    let deadline: Date?
    /// Opens the reminder editor.
    let onEdit: () -> Void
    /// Exports the reminder to the system calendar.
    let onAddToCalendar: () -> Void
    /// Exports the reminder as an ICS file.
    let onExportICS: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the upcoming reminder card.
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Next reminder")
                    .font(theme.typography.meta)
                    .foregroundStyle(theme.palette.accentForeground.opacity(0.85))
                    .textCase(.uppercase)
                Spacer()
                CountdownChip(date: reminderDate)
            }
            Text(SafeContent.plainText(taskTitle))
                .font(theme.typography.headline)
                .foregroundStyle(theme.palette.accentForeground)
                .fixedSize(horizontal: false, vertical: true)
            if let paperTitle {
                Text(SafeContent.plainText(paperTitle))
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.palette.accentForeground.opacity(0.85))
                    .lineLimit(2)
            }
            Text(reminderDate.formatted(date: .abbreviated, time: .shortened))
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.palette.accentForeground)
            if let deadline, deadline != reminderDate {
                Text("Calendar deadline: \(deadline.formatted(date: .abbreviated, time: .shortened))")
                    .font(theme.typography.footnote)
                    .foregroundStyle(theme.palette.accentForeground)
            }
            HStack(spacing: 8) {
                actionButton("Edit", symbol: "pencil", action: onEdit)
                actionButton("Calendar", symbol: "calendar.badge.plus", action: onAddToCalendar)
                actionButton("Export .ics", symbol: "square.and.arrow.up", action: onExportICS)
            }
        }
        .padding(theme.layout.cardPadding)
        .background(theme.palette.accent, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
        .shadow(
            color: theme.layout.floatingShadowColor,
            radius: theme.layout.floatingShadowRadius,
            y: theme.layout.floatingShadowY
        )
        .accessibilityElement(children: .contain)
    }

    /// Renders a compact action button on the accent card.
    private func actionButton(
        _ title: String,
        symbol: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(theme.typography.caption.weight(.semibold))
                .foregroundStyle(theme.palette.accentForeground)
                .padding(.horizontal, 10)
                .frame(minHeight: 44)
                .background(
                    theme.palette.accentForeground.opacity(0.16),
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
    }
}

/// A task row with completion checkbox, metadata, and reminder bell.
struct TaskRowView: View {
    /// The task shown.
    let task: TaskItem
    /// The stored reminder date, if any.
    let reminderDate: Date?
    /// Toggles task completion.
    let onToggle: () -> Void
    /// Opens the reminder editor.
    let onBell: () -> Void
    /// Opens the linked paper when available.
    let onOpenPaper: (() -> Void)?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the task row.
    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            AppCheckbox(
                isChecked: task.isCompleted,
                accessibilityLabel: task.isCompleted ? "Reopen \(task.title)" : "Complete \(task.title)",
                action: onToggle
            )
            VStack(alignment: .leading, spacing: 4) {
                titleView
                if let paperTitle = task.paperTitle {
                    Text(SafeContent.plainText(paperTitle))
                        .font(theme.typography.subheadline)
                        .foregroundStyle(theme.palette.textSecondary)
                        .lineLimit(2)
                }
                metadataView
            }
            .padding(.top, 8)
            Spacer(minLength: 0)
            AppIconButton(
                systemImage: reminderDate == nil ? "bell" : "bell.fill",
                accessibilityLabel: reminderDate == nil ? "Set reminder for \(task.title)" : "Edit reminder for \(task.title)",
                isActive: reminderDate != nil,
                action: onBell
            )
        }
        .padding(.vertical, 6)
        .padding(.horizontal, theme.layout.cardPadding)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: theme.layout.cardBorderWidth)
        }
    }

    /// Renders the task title, optionally opening the paper.
    @ViewBuilder
    private var titleView: some View {
        if let onOpenPaper {
            Button(action: onOpenPaper) {
                Text(SafeContent.plainText(task.title))
                    .font(theme.typography.headline)
                    .foregroundStyle(theme.palette.textPrimary)
                    .strikethrough(task.isCompleted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Open paper for \(task.title)"))
        } else {
            Text(SafeContent.plainText(task.title))
                .font(theme.typography.headline)
                .foregroundStyle(theme.palette.textPrimary)
                .strikethrough(task.isCompleted)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Renders due date, reminder state, and source labels.
    @ViewBuilder
    private var metadataView: some View {
        if let dueDate = task.dueDate {
            Text("Due \(dueDate.formatted(date: .abbreviated, time: .shortened))")
                .font(theme.typography.meta)
                .foregroundStyle(theme.palette.textMuted)
        }
        if let reminderDate {
            HStack(spacing: 6) {
                Image(systemName: "bell.fill")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.palette.accentText)
                    .accessibilityHidden(true)
                Text(reminderDate.formatted(date: .abbreviated, time: .shortened))
                    .font(theme.typography.meta)
                    .foregroundStyle(theme.palette.textSecondary)
                CountdownChip(date: reminderDate)
            }
        }
        if task.source == .local {
            Text("Local task")
                .font(theme.typography.caption)
                .foregroundStyle(theme.palette.textMuted)
        }
        if task.source == .liveAssignment {
            Text("Live assignment · completion gated")
                .font(theme.typography.caption)
                .foregroundStyle(theme.palette.textMuted)
        }
    }
}
