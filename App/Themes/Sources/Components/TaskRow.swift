import AltReviewKit
import SwiftUI

/// Task row with themed checkbox, metadata, and reminder bell.
public struct TaskRow: View {
    /// Task displayed by the row.
    public let task: TaskItem
    /// Current reminder date, if set.
    public let reminderDate: Date?
    /// Optional countdown label.
    public let countdown: String?
    /// Action to toggle completion.
    public let onToggle: () -> Void
    /// Action to set or edit the reminder.
    public let onBell: () -> Void
    /// Active theme from the environment.
    @Environment(\.theme) var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    /// The themed task row.
    public var body: some View {
        switch theme {
        case .margin: marginContainer
        case .nocturne: nocturneContainer
        case .tempo: tempoContainer
        }
    }

    /// Checkbox, title, metadata, and bell content.
    private var rowContent: some View {
        HStack(spacing: 8) {
            ThemedCheckbox(
                label: task.isCompleted ? "Mark \(task.title) incomplete" : "Mark \(task.title) complete",
                isOn: task.isCompleted,
                action: onToggle
            )
            taskDetails
            Spacer(minLength: 4)
            ThemedIconButton(
                label: reminderDate == nil ? "Set reminder for \(task.title)" : "Edit reminder for \(task.title)",
                systemImage: reminderDate == nil ? "bell" : "bell.fill",
                isActive: reminderDate != nil,
                fillsWhenActive: true,
                action: onBell
            )
        }
    }

    /// Task title, linked paper, and metadata.
    private var taskDetails: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(task.title)
                .font(theme.typography.font(for: .taskTitle))
                .tracking(theme.typography.tracking(for: .taskTitle))
                .foregroundStyle(task.isCompleted ? theme.palette.textMuted : theme.palette.textPrimary)
                .strikethrough(task.isCompleted)
            if let paperTitle = task.paperTitle {
                Text(paperTitle)
                    .font(theme.typography.font(for: .footnote))
                    .foregroundStyle(theme.palette.textMuted)
                    .lineLimit(1)
            }
            if !metaText.isEmpty {
                Text(metaText)
                    .font(theme.typography.font(for: .caption))
                    .foregroundStyle(theme.palette.textMuted)
                    .lineLimit(1)
            }
        }
    }

    /// Due date, reminder date, and countdown metadata.
    private var metaText: String {
        var parts: [String] = []
        if let dueDate = task.dueDate {
            parts.append("Due \(dueDate.formatted(date: .abbreviated, time: .shortened))")
        }
        if let reminderDate {
            parts.append("Reminder \(reminderDate.formatted(date: .abbreviated, time: .shortened))")
        }
        if let countdown {
            parts.append(countdown)
        }
        return parts.joined(separator: " · ")
    }

    /// Margin white row with hairline divider.
    private var marginContainer: some View {
        VStack(spacing: 0) {
            rowContent
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(theme.palette.surface)
            Divider().overlay(theme.palette.line)
        }
    }

    /// Nocturne hairline-divided row at reduced opacity when completed.
    private var nocturneContainer: some View {
        VStack(spacing: 0) {
            rowContent
                .padding(.vertical, 12)
                .opacity(task.isCompleted ? 0.72 : 1)
            Divider().overlay(theme.palette.line)
        }
    }

    /// Tempo individual white card with warm completed tint.
    private var tempoContainer: some View {
        rowContent
            .padding(8)
            .background(task.isCompleted ? theme.palette.surfaceSecondary : theme.palette.surface, in: shape)
            .overlay(shape.stroke(theme.palette.line, lineWidth: 1))
    }

    /// Rounded task card shape.
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
