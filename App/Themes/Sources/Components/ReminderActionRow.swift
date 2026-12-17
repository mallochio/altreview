import SwiftUI

/// Reminder set/edit row with an optional calendar export action.
struct ReminderActionRow: View {
    /// Current reminder date, or nil when unset.
    let date: Date?
    /// Primary text color.
    let foreground: Color
    /// Reminder icon background.
    let iconBackground: Color
    /// Reminder and calendar icon foreground.
    let iconForeground: Color
    /// Calendar action background.
    let calendarBackground: Color
    /// Calendar action icon color.
    let calendarForeground: Color
    /// Action to set or edit the reminder.
    let onSetReminder: () -> Void
    /// Optional action to add the reminder to Calendar.
    let onAddToCalendar: (() -> Void)?
    /// Active theme from the environment.
    @Environment(\.theme) var theme

    /// The reminder row.
    var body: some View {
        HStack(spacing: 8) {
            reminderButton
            if let onAddToCalendar {
                calendarButton(action: onAddToCalendar)
            }
        }
    }

    /// Reminder set/edit button.
    private var reminderButton: some View {
        Button(action: onSetReminder) {
            HStack(spacing: 10) {
                Image(systemName: date == nil ? "bell" : "bell.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(iconForeground)
                    .frame(width: 36, height: 36)
                    .background(iconBackground, in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Reminder")
                        .font(theme.typography.font(for: .caption))
                        .foregroundStyle(foreground)
                    Text(reminderText)
                        .font(theme.typography.font(for: .footnote))
                        .foregroundStyle(foreground.opacity(0.75))
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(date == nil ? "Set reminder" : "Edit reminder, \(reminderText)")
    }

    /// Calendar export icon button.
    private func calendarButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "calendar")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(calendarForeground)
                .frame(width: 44, height: 44)
                .background(calendarBackground, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add reminder to Calendar")
    }

    /// Human-readable reminder date or placeholder.
    private var reminderText: String {
        guard let date else { return "Set a private reminder" }
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}
