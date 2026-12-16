import AltReviewKit
import SwiftUI

/// Linked next-step card with completion and private reminder controls.
public struct NextStepCard: View {
    /// Linked task, if any.
    public let task: TaskItem?
    /// Whether the linked task is completed.
    public let isCompleted: Bool
    /// Current reminder date, if set.
    public let reminderDate: Date?
    /// Action to toggle task completion.
    public let onToggleComplete: () -> Void
    /// Action to set or edit the reminder.
    public let onSetReminder: () -> Void
    /// Optional action to add the reminder to Calendar.
    public let onAddToCalendar: (() -> Void)?
    /// Active theme from the environment.
    @Environment(\.theme) var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    /// The themed next-step card.
    public var body: some View {
        switch theme {
        case .margin: marginCard
        case .nocturne: nocturneCard
        case .tempo: tempoCard
        }
    }

    /// Task title or a generic fallback.
    private var title: String {
        task?.title ?? "Next step"
    }

    /// Linked paper title, if present.
    private var paperTitle: String? {
        task?.paperTitle
    }

    /// Primary completion button.
    private var primaryButton: some View {
        ThemedButton(
            title: isCompleted ? "Completed" : "Mark complete",
            systemImage: isCompleted ? "checkmark.circle.fill" : "checkmark.circle",
            style: .primary,
            isLoading: false,
            isEnabled: true,
            action: onToggleComplete
        )
    }

    /// Section label for Margin and Nocturne.
    private var label: some View {
        Text("NEXT STEP")
            .font(theme.typography.font(for: .gistLabel))
            .tracking(theme.typography.tracking(for: .gistLabel))
            .foregroundStyle(theme == .margin ? theme.palette.accentText : theme.palette.accent)
    }

    /// Margin white card with primary button and reminder block.
    private var marginCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            label
            Text(title)
                .font(theme.typography.font(for: .sectionTitle))
                .tracking(theme.typography.tracking(for: .sectionTitle))
                .foregroundStyle(theme.palette.textPrimary)
            if let paperTitle {
                Text(paperTitle)
                    .font(theme.typography.font(for: .uiBody))
                    .foregroundStyle(theme.palette.textMuted)
            }
            ReminderActionRow(
                date: reminderDate,
                foreground: theme.palette.textPrimary,
                iconBackground: theme.palette.surface,
                iconForeground: theme.palette.accentText,
                calendarBackground: theme.palette.surface,
                calendarForeground: theme.palette.accentText,
                onSetReminder: onSetReminder,
                onAddToCalendar: onAddToCalendar
            )
            .padding(12)
            .background(theme.palette.accentSoft, in: shape)
            primaryButton
        }
        .padding(18)
        .background(theme.palette.surface, in: shape)
        .overlay(shape.stroke(theme.palette.line, lineWidth: 1))
        .shadow(color: theme.layout.cardShadowColor, radius: theme.layout.cardShadowRadius, y: theme.layout.cardShadowY)
    }

    /// Nocturne hairline-topped section with lime primary button.
    private var nocturneCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Divider().overlay(theme.palette.line)
            label
            Text(title)
                .font(theme.typography.font(for: .sectionTitle))
                .tracking(theme.typography.tracking(for: .sectionTitle))
                .foregroundStyle(theme.palette.textPrimary)
            if let paperTitle {
                Text(paperTitle)
                    .font(theme.typography.font(for: .uiBody))
                    .foregroundStyle(theme.palette.textMuted)
            }
            ReminderActionRow(
                date: reminderDate,
                foreground: theme.palette.textPrimary,
                iconBackground: theme.palette.surface,
                iconForeground: theme.palette.accent,
                calendarBackground: theme.palette.surface,
                calendarForeground: theme.palette.accent,
                onSetReminder: onSetReminder,
                onAddToCalendar: onAddToCalendar
            )
            .padding(12)
            .background(theme.palette.surface, in: shape)
            .overlay(shape.stroke(theme.palette.line, lineWidth: 1))
            primaryButton
        }
        .padding(.top, 14)
    }

    /// Tempo ink card with yellow pill label and cream reminder block.
    private var tempoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            tempoLabel
            Text(title)
                .font(theme.typography.font(for: .sectionTitle))
                .tracking(theme.typography.tracking(for: .sectionTitle))
                .foregroundStyle(theme.palette.background)
            if let paperTitle {
                Text(paperTitle)
                    .font(theme.typography.font(for: .uiBody))
                    .foregroundStyle(theme.palette.background.opacity(0.72))
            }
            tempoReminderRow
            primaryButton
        }
        .padding(20)
        .background(theme.palette.textPrimary, in: shape)
    }

    /// Yellow pill label on the Tempo ink card.
    private var tempoLabel: some View {
        Text("NEXT STEP")
            .font(theme.typography.font(for: .gistLabel))
            .tracking(theme.typography.tracking(for: .gistLabel))
            .foregroundStyle(theme.palette.highlightForeground)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(theme.palette.highlight, in: Capsule())
    }

    /// Cream reminder block on the Tempo ink card.
    private var tempoReminderRow: some View {
        ReminderActionRow(
            date: reminderDate,
            foreground: theme.palette.background,
            iconBackground: theme.palette.highlight,
            iconForeground: theme.palette.textPrimary,
            calendarBackground: theme.palette.background.opacity(0.12),
            calendarForeground: theme.palette.highlight,
            onSetReminder: onSetReminder,
            onAddToCalendar: onAddToCalendar
        )
        .padding(10)
        .background(theme.palette.background.opacity(0.10), in: shape)
        .overlay(shape.stroke(theme.palette.background.opacity(0.14), lineWidth: 1))
    }

    /// Rounded card shape.
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
