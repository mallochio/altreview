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
        await waitForReminderCommit()
        let latest = pendingReminderRequests[key] == request
        if latest { pendingReminderRequests[key] = nil }
        guard latest, revision == modeRevision, !isClearingData else {
            if outcome == .scheduled { dependencies.reminderScheduler.cancelReminder(identifier: request) }
            return .rejected("The active data changed. Set the reminder again.")
        }
        if case let .failed(message) = outcome { return .rejected(message) }
        let id = outcome == .scheduled ? request : nil
        guard await commitReminder(taskID: taskID, date: date, notificationID: id) else {
            if let id { dependencies.reminderScheduler.cancelReminder(identifier: id) }
            return .rejected("Couldn't save the reminder. Try again.")
        }
        return id == nil ? .savedWithoutNotification : .saved
    }

    /// Removes a reminder and cancels its local notification.
    func removeReminder(taskID: String) async -> Bool {
        let revision = modeRevision
        await waitForReminderCommit()
        guard revision == modeRevision, !isClearingData else { return false }
        pendingReminderRequests[reminderIdentifier(for: taskID)] = nil
        return await commitReminder(taskID: taskID, date: nil, notificationID: nil)
    }

    /// Waits for the final reminder write without blocking pending permission prompts.
    func waitForReminderCommit() async {
        while let reminderCommit { _ = await reminderCommit.value }
    }

    /// Returns the notification ID, including the deterministic ID from earlier app data.
    func storedReminderID(taskID: String, state: LocalState) -> String? {
        state.reminderNotificationIDs?[taskID] ?? (state.reminders[taskID] == nil ? nil : reminderIdentifier(for: taskID))
    }

    /// Commits the reminder before cancelling the old request or publishing the new state.
    private func commitReminder(taskID: String, date: Date?, notificationID: String?) async -> Bool {
        let previousID = storedReminderID(taskID: taskID, state: localState)
        var updated = localState
        updated.reminders[taskID] = date
        if updated.reminderNotificationIDs == nil { updated.reminderNotificationIDs = [:] }
        updated.reminderNotificationIDs?[taskID] = notificationID
        let commit = Task {
            defer { reminderCommit = nil }
            do {
                try await dependencies.localStore.save(updated, mode: mode)
            } catch {
                return false
            }
            localState.reminders[taskID] = date
            if localState.reminderNotificationIDs == nil { localState.reminderNotificationIDs = [:] }
            localState.reminderNotificationIDs?[taskID] = notificationID
            if let previousID { dependencies.reminderScheduler.cancelReminder(identifier: previousID) }
            return true
        }
        reminderCommit = commit
        return await commit.value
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
