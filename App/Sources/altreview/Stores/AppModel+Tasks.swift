import AltReviewKit
import Foundation

extension AppModel {
    /// Pending tasks in display order.
    var pendingTasks: [TaskItem] {
        tasks.filter { !$0.isCompleted }
    }

    /// Completed tasks in display order.
    var completedTasks: [TaskItem] {
        tasks.filter(\.isCompleted)
    }

    /// Number of pending tasks shown in the tab badge.
    var pendingTaskCount: Int {
        pendingTasks.count
    }

    /// The soonest reminder attached to a pending task.
    var nextReminder: (task: TaskItem, date: Date)? {
        pendingTasks.compactMap { task -> (task: TaskItem, date: Date)? in
            guard let date = localState.reminders[task.id] else {
                return nil
            }
            return (task, date)
        }.min { $0.date < $1.date }
    }

    /// Returns the stored reminder date for a task.
    func reminderDate(for taskID: String) -> Date? {
        localState.reminders[taskID]
    }

    /// Loads service tasks and merges them with local state.
    func loadTasks() async {
        let revision = modeRevision
        tasksAreLoading = true
        tasksError = nil
        defer { if revision == modeRevision { tasksAreLoading = false } }
        do {
            let loaded = try await service.tasks()
            guard revision == modeRevision else { return }
            baseTasks = loaded
        } catch {
            guard revision == modeRevision else { return }
            baseTasks = []
            if case .capabilityUnavailable? = error as? AltReviewError {
                tasksError = nil
            } else {
                tasksError = message(for: error)
            }
        }
        tasks = mergedTasks()
    }

    /// Completes or reopens a task, gating live assignments.
    func toggleTask(_ task: TaskItem) async -> TaskToggleResult {
        if task.source == .liveAssignment {
            return await completeLiveAssignment(task)
        }
        let target = !task.isCompleted
        guard await updateLocalState({ state in
            if task.source == .local {
                if let index = state.localTasks.firstIndex(where: { $0.id == task.id }) {
                    state.localTasks[index].isCompleted = target
                }
            } else {
                state.taskCompletionOverrides[task.id] = target
            }
        }) else {
            return .failed("Couldn't update the task. Try again.")
        }
        tasks = mergedTasks()
        showToast(target ? "Task completed" : "Task reopened", style: target ? .success : .info)
        return .updated
    }

    /// Adds a local task and returns a validation message on failure.
    func addLocalTask(
        title: String,
        paperID: String?,
        paperTitle: String?,
        dueDate: Date?
    ) async -> String? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return "Enter a task title."
        }
        if let dueDate, dueDate <= Date() {
            return "Choose a due time in the future."
        }
        let task = TaskItem(
            id: "local-\(UUID().uuidString)",
            title: trimmed,
            paperID: paperID,
            paperTitle: paperTitle,
            dueDate: dueDate,
            kind: .read,
            source: .local,
            isCompleted: false
        )
        guard await updateLocalState({ $0.localTasks.append(task) }) else {
            return "Couldn't add the task. Try again."
        }
        tasks = mergedTasks()
        return nil
    }

    /// Clears local data and reminders for the active mode namespace.
    func clearLocalData() async {
        guard !isClearingData else { return }
        isClearingData = true
        defer { isClearingData = false }
        let erased: LocalState
        do {
            erased = try await clearActiveNamespace()
        } catch {
            showToast("Couldn't clear local data. Try again.", style: .error)
            return
        }
        let identifiers = [localState, erased].flatMap { state in
            state.reminders.keys.compactMap { storedReminderID(taskID: $0, state: state) }
        }
        Set(identifiers).forEach { dependencies.reminderScheduler.cancelReminder(identifier: $0) }
        localState = LocalState()
        savedOnly = false
        tasks = mergedTasks()
        await loadActiveMode()
        showToast("Local data cleared")
    }

    /// Prepares a preview for a live task completion when supported.
    private func completeLiveAssignment(_ task: TaskItem) async -> TaskToggleResult {
        guard let state = capabilityState(for: .taskCompletion) else {
            return .unavailable(.requiresOfficialApproval(reason: "Live task completion is not enabled."))
        }
        guard case .supported = state else {
            return .unavailable(state)
        }
        do {
            let preview = try await service.prepareTaskCompletion(taskID: task.id)
            return .needsConfirmation(preview)
        } catch {
            return .failed(message(for: error))
        }
    }

    /// Combines service tasks with local overrides and local tasks.
    private func mergedTasks() -> [TaskItem] {
        var merged = baseTasks.map { task -> TaskItem in
            var copy = task
            if let override = localState.taskCompletionOverrides[task.id] {
                copy.isCompleted = override
            }
            return copy
        }
        merged.append(contentsOf: localState.localTasks)
        return merged
    }
}
