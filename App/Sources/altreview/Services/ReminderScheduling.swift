import Foundation
import UserNotifications

/// Schedules private, content-free local notifications for task reminders.
@MainActor
protocol ReminderScheduling: AnyObject {
    /// Schedules a generic reminder notification with the supplied identifier.
    func scheduleReminder(identifier: String, date: Date) async -> ReminderScheduleOutcome
    /// Cancels a scheduled reminder notification.
    func cancelReminder(identifier: String)
}

/// Device-backed reminder scheduler using local notifications only.
@MainActor
final class DeviceReminderScheduler: ReminderScheduling {
    /// The notification center used for scheduling.
    private let center: UNUserNotificationCenter

    /// Creates a scheduler for the supplied notification center.
    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    /// Requests permission when needed and schedules a generic reminder.
    func scheduleReminder(identifier: String, date: Date) async -> ReminderScheduleOutcome {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound])
            guard granted else {
                return .permissionDenied
            }
            let content = UNMutableNotificationContent()
            content.title = "altreview reminder"
            content.body = "A reminder is due."
            content.sound = .default
            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute, .second],
                from: date
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )
            try await center.add(request)
            return .scheduled
        } catch {
            return .failed("Could not schedule the reminder.")
        }
    }

    /// Removes pending and delivered notifications for an identifier.
    func cancelReminder(identifier: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        center.removeDeliveredNotifications(withIdentifiers: [identifier])
    }
}
