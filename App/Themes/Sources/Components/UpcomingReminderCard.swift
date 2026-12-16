import SwiftUI

/// Next reminder card with countdown chip, edit, and calendar actions.
public struct UpcomingReminderCard: View {
    /// Title of the linked task.
    public let taskTitle: String
    /// Optional linked paper title.
    public let paperTitle: String?
    /// Date and time of the reminder.
    public let reminderDate: Date
    /// Human-readable countdown label.
    public let countdown: String
    /// Action to edit the reminder.
    public let onEdit: () -> Void
    /// Action to add the reminder to Calendar.
    public let onAddToCalendar: () -> Void
    /// Active theme from the environment.
    @Environment(\.theme) var theme

    /// The themed upcoming reminder card.
    public var body: some View {
        switch theme {
        case .margin: marginCard
        case .nocturne: nocturneCard
        case .tempo: tempoCard
        }
    }

    /// Formatted reminder date and time.
    private var dateText: String {
        reminderDate.formatted(date: .abbreviated, time: .shortened)
    }

    /// Margin royal-blue card with highlighter countdown chip.
    private var marginCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                label(foreground: theme.palette.accentForeground.opacity(0.8))
                Spacer(minLength: 4)
                countdownChip(background: theme.palette.highlight, foreground: theme.palette.highlightForeground)
            }
            cardText(foreground: theme.palette.accentForeground, secondary: theme.palette.accentForeground.opacity(0.78))
            actions(foreground: theme.palette.accentForeground)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.accent, in: shape)
    }

    /// Nocturne lime card with inverted dark countdown chip.
    private var nocturneCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                label(foreground: theme.palette.accentForeground.opacity(0.72))
                Spacer(minLength: 4)
                countdownChip(background: theme.palette.accentForeground, foreground: theme.palette.accent)
            }
            cardText(foreground: theme.palette.accentForeground, secondary: theme.palette.accentForeground.opacity(0.72))
            actions(foreground: theme.palette.accentForeground)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.accent, in: shape)
    }

    /// Tempo lilac card with yellow icon circle and white countdown chip.
    private var tempoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            tempoHeader
            actions(foreground: theme.palette.textPrimary)
                .padding(.leading, 50)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.secondaryAccent, in: shape)
    }

    /// Tempo header with icon, details, and countdown chip.
    private var tempoHeader: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "bell.fill")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(theme.palette.textPrimary)
                .frame(width: 38, height: 38)
                .background(theme.palette.highlight, in: Circle())
                .accessibilityHidden(true)
            tempoDetails
            Spacer(minLength: 4)
            countdownChip(background: theme.palette.surface, foreground: theme.palette.textPrimary)
        }
    }

    /// Tempo date, task, and paper details.
    private var tempoDetails: some View {
        VStack(alignment: .leading, spacing: 2) {
            label(foreground: theme.palette.textPrimary.opacity(0.7))
            Text(dateText)
                .font(theme.typography.font(for: .countdownTime))
                .tracking(theme.typography.tracking(for: .countdownTime))
                .foregroundStyle(theme.palette.textPrimary)
            Text(taskTitle)
                .font(theme.typography.font(for: .cardTitle))
                .tracking(theme.typography.tracking(for: .cardTitle))
                .foregroundStyle(theme.palette.textPrimary)
            if let paperTitle {
                Text(paperTitle)
                    .font(theme.typography.font(for: .footnote))
                    .foregroundStyle(theme.palette.textSecondary)
                    .lineLimit(1)
            }
        }
    }

    /// Upcoming label text.
    private func label(foreground: Color) -> some View {
        Text("UPCOMING")
            .font(theme.typography.font(for: .meta))
            .tracking(theme.typography.tracking(for: .meta))
            .foregroundStyle(foreground)
    }

    /// Date, task, and optional paper text for Margin and Nocturne cards.
    private func cardText(foreground: Color, secondary: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(dateText)
                .font(theme.typography.font(for: .countdownTime))
                .tracking(theme.typography.tracking(for: .countdownTime))
                .foregroundStyle(foreground)
            Text(taskTitle)
                .font(theme.typography.font(for: .uiBody))
                .foregroundStyle(foreground)
            if let paperTitle {
                Text(paperTitle)
                    .font(theme.typography.font(for: .footnote))
                    .foregroundStyle(secondary)
                    .lineLimit(1)
            }
        }
    }

    /// Countdown pill shown in the card header.
    private func countdownChip(background: Color, foreground: Color) -> some View {
        Text(countdown)
            .font(theme.typography.font(for: .meta))
            .tracking(theme.typography.tracking(for: .meta))
            .foregroundStyle(foreground)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(background, in: Capsule())
    }

    /// Edit and Add to Calendar text actions.
    private func actions(foreground: Color) -> some View {
        HStack(spacing: 8) {
            ThemeTextAction(title: "Edit", foreground: foreground, action: onEdit)
            ThemeTextAction(title: "Add to Calendar", foreground: foreground, action: onAddToCalendar)
        }
    }

    /// Rounded card shape.
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius, style: .continuous)
    }
}
