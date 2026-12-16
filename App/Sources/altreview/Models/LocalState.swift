import AltReviewKit
import Foundation

/// Local, per-mode state persisted on device.
struct LocalState: Codable, Equatable, Sendable {
    /// Papers the reader saved for later.
    var savedPaperIDs: Set<String> = []
    /// Completion overrides keyed by task identifier.
    var taskCompletionOverrides: [String: Bool] = [:]
    /// Tasks created locally by the reader.
    var localTasks: [TaskItem] = []
    /// Reminder dates keyed by task identifier.
    var reminders: [String: Date] = [:]
    /// The scheduled notification ID for each reminder, if one was granted.
    var reminderNotificationIDs: [String: String]?
    /// The venue selected to filter the feed, if any.
    var selectedVenueID: String?
}

/// Result of requesting a local notification for a reminder.
enum ReminderScheduleOutcome: Equatable, Sendable {
    /// The notification was scheduled.
    case scheduled
    /// Notification permission was denied; the reminder remains in the app.
    case permissionDenied
    /// Scheduling failed for another reason.
    case failed(String)
}

/// Result of saving a reminder in the app.
enum ReminderSaveResult: Equatable, Sendable {
    /// The reminder and its notification were saved.
    case saved
    /// The date was saved locally because notifications are disabled.
    case savedWithoutNotification
    /// The save was rejected without changing the previous reminder.
    case rejected(String)
}

/// Result of exporting a reminder to the system calendar.
enum CalendarExportOutcome: Equatable, Sendable {
    /// The event was saved.
    case saved
    /// Calendar access was denied.
    case permissionDenied
    /// Saving failed for another reason.
    case failed(String)
}

/// Result of a task completion request.
enum TaskToggleResult: Equatable, Sendable {
    /// The task state changed locally.
    case updated
    /// A write preview must be confirmed before completing a live assignment.
    case needsConfirmation(WritePreview)
    /// The feature is not available in the current mode or build.
    case unavailable(CapabilityState)
    /// The request failed with a message.
    case failed(String)
}
