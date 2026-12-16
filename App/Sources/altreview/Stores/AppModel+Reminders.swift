import Foundation

extension AppModel {
    /// Validates and stores a reminder, scheduling a local notification.
    func setReminder(taskID: String, date: Date) async -> ReminderSaveResult {
        if let error = ReminderDates.validationError(for: date) {
            return .invalid(error)
        }
        let outcome = await dependencies.reminderScheduler.scheduleReminder(
            identifier: reminderIdentifier(for: taskID),
            date: date
        )
        localState.reminders[taskID] = date
        await persist()
        return .saved(outcome)
    }

    /// Removes a reminder and cancels its local notification.
    func removeReminder(taskID: String) async {
        dependencies.reminderScheduler.cancelReminder(identifier: reminderIdentifier(for: taskID))
        localState.reminders.removeValue(forKey: taskID)
        await persist()
    }

    /// Exports the stored reminder to the system calendar.
    func exportCalendar(taskID: String) async -> CalendarExportOutcome? {
        guard let date = localState.reminders[taskID] else {
            return nil
        }
        return await dependencies.calendarExporter.exportReminder(date: date)
    }

    /// Exports a reminder and presents a user-visible result.
    func showCalendarResult(taskID: String) async {
        switch await exportCalendar(taskID: taskID) {
        case .saved:
            showToast("Added to Calendar", style: .success)
        case .permissionDenied:
            showToast("Calendar access is off", style: .error)
        case let .failed(message):
            showToast(message, style: .error)
        case nil:
            showToast("Save the reminder first")
        }
    }

    /// Writes an ICS file for the stored reminder and returns its URL.
    func exportICS(taskID: String) async -> URL? {
        guard let date = localState.reminders[taskID] else {
            return nil
        }
        do {
            return try ICSExporter.writeFile(taskID: taskID, date: date)
        } catch {
            showToast("Could not create the calendar file.", style: .error)
            return nil
        }
    }

    /// Builds a notification identifier namespaced by mode and task.
    func reminderIdentifier(for taskID: String) -> String {
        let safeTask = ICSExporter.safeIdentifier(taskID)
        return "altreview.\(mode.rawValue).reminder.\(safeTask)"
    }
}
