import Foundation

/// Pure date helpers for reminder presets, validation, and countdowns.
enum ReminderDates {
    /// Returns a validation message when the date is not in the future.
    static func validationError(for date: Date, now: Date = Date()) -> String? {
        date > now ? nil : "Choose a time in the future."
    }

    /// Three hours from the reference date.
    static func inThreeHours(from now: Date = Date()) -> Date {
        now.addingTimeInterval(3 * 3600)
    }

    /// Tomorrow at 9 AM in the supplied calendar.
    static func tomorrowAtNine(from now: Date = Date(), calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: now)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: start)
            ?? start.addingTimeInterval(86400)
        return calendar.date(byAdding: .hour, value: 9, to: tomorrow)
            ?? tomorrow.addingTimeInterval(9 * 3600)
    }

    /// Three days from the reference date.
    static func inThreeDays(from now: Date = Date()) -> Date {
        now.addingTimeInterval(3 * 86400)
    }

    /// A compact countdown label for a reminder date.
    static func countdown(to date: Date, now: Date = Date()) -> String {
        let seconds = Int(date.timeIntervalSince(now))
        guard seconds > 0 else {
            return "Passed"
        }
        let days = seconds / 86400
        let hours = (seconds % 86400) / 3600
        let minutes = (seconds % 3600) / 60
        if days > 0 {
            return hours > 0 ? "\(days)d \(hours)h" : "\(days)d"
        }
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return minutes > 0 ? "\(minutes)m" : "<1m"
    }

    /// A VoiceOver-friendly description of a countdown.
    static func accessibleCountdown(to date: Date, now: Date = Date()) -> String {
        let label = countdown(to: date, now: now)
        if label == "Passed" {
            return "Reminder time has passed"
        }
        return "Reminder in \(label)"
    }
}
