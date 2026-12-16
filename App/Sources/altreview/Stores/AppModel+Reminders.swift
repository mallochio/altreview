import Foundation

extension AppModel {
    /// Validates and stores a reminder, scheduling a local notification.
    func setReminder(taskID: String, date: Date) async -> ReminderSaveResult {
        guard !isClearingData else { return .rejected("Local data is being cleared.") }
        if let error = ReminderDates.validationError(for: date) {
            return .rejected(error)
        }
        let revision = modeRevision
        let key = reminderIdentifier(for: taskID)
        let request = "\(key).\(UUID().uuidString)"
        pendingReminderRequests[key] = request
        let outcome = await dependencies.reminderScheduler.scheduleReminder(identifier: request, date: date)
        let latest = pendingReminderRequests[key] == request
        if latest { pendingReminderRequests[key] = nil }
        guard latest, revision == modeRevision, !isClearingData else {
            if outcome == .scheduled { dependencies.reminderScheduler.cancelReminder(identifier: request) }
            return .rejected("The active data changed. Set the reminder again.")
        }
        if case let .failed(message) = outcome { return .rejected(message) }
        cancelStoredReminder(taskID: taskID)
        if outcome == .scheduled {
            if localState.reminderNotificationIDs == nil { localState.reminderNotificationIDs = [:] }
            localState.reminderNotificationIDs?[taskID] = request
        }
        localState.reminders[taskID] = date
        await persist()
        return outcome == .scheduled ? .saved : .savedWithoutNotification
    }

    /// Removes a reminder and cancels its local notification.
    func removeReminder(taskID: String) async {
        pendingReminderRequests[reminderIdentifier(for: taskID)] = nil
        cancelStoredReminder(taskID: taskID)
        localState.reminders.removeValue(forKey: taskID)
        await persist()
    }

    /// Cancels only the notification stored for this reminder, including earlier app data.
    func cancelStoredReminder(taskID: String) {
        if let id = localState.reminderNotificationIDs?.removeValue(forKey: taskID) {
            dependencies.reminderScheduler.cancelReminder(identifier: id)
        } else if localState.reminders[taskID] != nil {
            dependencies.reminderScheduler.cancelReminder(identifier: reminderIdentifier(for: taskID))
        }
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
