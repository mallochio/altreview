import Foundation

extension AppModel {
    /// Validates and stores a reminder, scheduling a local notification.
    func setReminder(taskID: String, date: Date) async -> ReminderSaveResult {
        guard !isClearingData else { return .invalid("Local data is being cleared.") }
        if let error = ReminderDates.validationError(for: date) {
            return .invalid(error)
        }
        let revision = modeRevision
        let identifier = reminderIdentifier(for: taskID)
        let outcome = await dependencies.reminderScheduler.scheduleReminder(
            identifier: identifier,
            date: date
        )
        guard revision == modeRevision, !isClearingData else {
            dependencies.reminderScheduler.cancelReminder(identifier: identifier)
            return .invalid("The active data changed. Set the reminder again.")
        }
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

    /// Exports the task deadline to the calendar, using the reminder if it has no deadline.
    func exportCalendar(taskID: String) async -> CalendarExportOutcome? {
        guard let date = calendarDate(taskID: taskID) else {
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
            showToast("Set a deadline or save a reminder first")
        }
    }

    /// Writes an ICS file for the stored reminder and returns its URL.
    func exportICS(taskID: String) async -> URL? {
        guard let date = calendarDate(taskID: taskID) else {
            return nil
        }
        do {
            return try ICSExporter.writeFile(date: date)
        } catch {
            showToast("Could not create the calendar file.", style: .error)
            return nil
        }
    }

    /// Builds a notification identifier namespaced by mode and task.
    func reminderIdentifier(for taskID: String) -> String {
        "altreview.\(mode.rawValue).reminder.\(taskID)"
    }

    /// Resolves the same calendar start date for both export formats.
    private func calendarDate(taskID: String) -> Date? {
        tasks.first { $0.id == taskID }?.dueDate ?? localState.reminders[taskID]
    }
}
