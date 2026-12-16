@testable import altreview
import Foundation
import Testing

struct CalendarExportTests {
    @Test func exportsPrivateOneHourReminder() throws {
        let start = try #require(ISO8601DateFormatter().date(from: "2026-12-16T09:25:00Z"))
        let exportID = try #require(UUID(uuidString: "10000000-2000-3000-4000-500000000000"))
        let event = ICSExporter.icsString(exportID: exportID, date: start, now: start.addingTimeInterval(-60))
        let lines = event.components(separatedBy: "\r\n")
        #expect(lines.filter { $0 == "BEGIN:VEVENT" }.count == 1)
        #expect(lines.contains("DTSTART:20261216T092500Z"))
        #expect(lines.contains("DTEND:20261216T102500Z"))
        #expect(lines.contains("DTSTAMP:20261216T092400Z"))
        #expect(lines.contains("UID:altreview-reminder-\(exportID.uuidString)-1797413100@altreview.local"))
        #expect(lines.contains("PRODID:-//altreview//Reader//EN"))
        #expect(lines.filter { $0.hasPrefix("SUMMARY:") } == ["SUMMARY:altreview reminder"])
        #expect(lines.filter { $0.hasPrefix("DESCRIPTION:") } == ["DESCRIPTION:altreview reminder", "DESCRIPTION:altreview reminder"])
        #expect(lines.contains("ACTION:DISPLAY"))
        #expect(lines.contains("TRIGGER:-PT15M"))
    }

    @MainActor
    @Test func bothExportsUseDeadlineRatherThanNotificationTime() async throws {
        let calendar = RecordingCalendar()
        let model = try AppModel(dependencies: testDependencies(calendar: calendar))
        let deadline = try #require(ISO8601DateFormatter().date(from: "2099-12-16T09:25:00Z"))
        let before = deadline.addingTimeInterval(-3600)
        let error = await model.addLocalTask(title: "Private task title", paperID: nil, paperTitle: nil, dueDate: deadline)
        #expect(error == nil)
        let task = try #require(model.pendingTasks.first)
        #expect(await model.setReminder(taskID: task.id, date: before) == .savedWithoutNotification)
        #expect(await model.exportCalendar(taskID: task.id) == .saved)
        #expect(calendar.start == deadline)
        let exported = await model.exportICS(taskID: task.id)
        let file = try #require(exported)
        let content = try String(contentsOf: file, encoding: .utf8)
        #expect(content.contains("DTSTART:20991216T092500Z"))
        #expect(!content.contains("Private task title"))
        #expect(!content.contains(task.id))
        #expect(!file.lastPathComponent.contains(task.id))
    }

    @MainActor
    @Test func delayedReminderCannotCrossModesOrCancelNewerSchedule() async throws {
        let scheduler = TestReminderScheduler()
        scheduler.delay = true
        let dependencies = try testDependencies(scheduler: scheduler)
        let model = AppModel(dependencies: dependencies)
        await model.bootstrap()
        let sampleTaskID = try #require(model.pendingTasks.first?.id)
        let saving = Task { await model.setReminder(taskID: sampleTaskID, date: Date().addingTimeInterval(3600)) }
        for await _ in scheduler.started { break }
        await model.switchMode(to: .live)
        #expect(model.reminderDate(for: sampleTaskID) == nil)
        await model.switchMode(to: .sample)
        scheduler.delay = false
        scheduler.immediateOutcome = .scheduled
        let later = Date().addingTimeInterval(7200)
        #expect(await model.setReminder(taskID: sampleTaskID, date: later) == .saved)
        scheduler.finish?.resume(returning: .scheduled)
        guard case .rejected = await saving.value else {
            Issue.record("Expected a reminder from the previous mode to be rejected")
            return
        }
        #expect(model.reminderDate(for: sampleTaskID) == later)
        let live = await dependencies.localStore.load(mode: .live)
        #expect(live.reminders.isEmpty)
        #expect(Set(scheduler.scheduled).count == 2)
        #expect(scheduler.cancelled == Array(scheduler.scheduled.prefix(1)))
    }

    @MainActor
    @Test func failedReminderEditKeepsPreviousSchedule() async throws {
        let scheduler = TestReminderScheduler()
        scheduler.immediateOutcome = .scheduled
        let dependencies = try testDependencies(scheduler: scheduler)
        let model = AppModel(dependencies: dependencies)
        await model.bootstrap()
        let taskID = try #require(model.pendingTasks.first?.id)
        let original = Date(timeIntervalSince1970: Date().timeIntervalSince1970.rounded() + 3600)
        #expect(await model.setReminder(taskID: taskID, date: original) == .saved)
        let notificationID = try #require(scheduler.scheduled.first)

        scheduler.immediateOutcome = .failed("Scheduling unavailable")
        let edited = await model.setReminder(taskID: taskID, date: original.addingTimeInterval(1800))
        let stored = await dependencies.localStore.load(mode: .sample)
        #expect(edited == .rejected("Scheduling unavailable"))
        #expect(model.reminderDate(for: taskID) == original)
        #expect(stored.reminders[taskID] == original)
        #expect(stored.reminderNotificationIDs?[taskID] == notificationID)
        #expect(scheduler.cancelled.isEmpty)
    }

    @MainActor
    @Test func failedLocalClearKeepsStoredDataAndNotification() async throws {
        let scheduler = TestReminderScheduler()
        scheduler.immediateOutcome = .scheduled
        let dependencies = try testDependencies(scheduler: scheduler, fileManager: RemovalDeniedFileManager())
        let model = AppModel(dependencies: dependencies)
        await model.bootstrap()
        #expect(await model.addLocalTask(title: "Keep this task", paperID: nil, paperTitle: nil, dueDate: nil) == nil)
        let task = try #require(model.pendingTasks.first { $0.title == "Keep this task" })
        let date = Date(timeIntervalSince1970: Date().timeIntervalSince1970.rounded() + 3600)
        #expect(await model.setReminder(taskID: task.id, date: date) == .saved)
        let notificationID = try #require(scheduler.scheduled.first)

        await model.clearLocalData()

        let stored = await dependencies.localStore.load(mode: .sample)
        #expect(model.pendingTasks.contains { $0.id == task.id })
        #expect(model.reminderDate(for: task.id) == date)
        #expect(stored.reminders[task.id] == date)
        #expect(stored.reminderNotificationIDs?[task.id] == notificationID)
        #expect(scheduler.cancelled.isEmpty)
        #expect(model.toast?.style == .error)
    }

    @MainActor
    @Test func failedDiskWriteCancelsOnlyReplacement() async throws {
        let scheduler = TestReminderScheduler()
        scheduler.immediateOutcome = .scheduled
        let dependencies = try testDependencies(scheduler: scheduler) { data, url in
            guard !FileManager.default.fileExists(atPath: url.path) else { throw CocoaError(.fileWriteNoPermission) }
            try data.write(to: url, options: .atomic)
        }
        let model = AppModel(dependencies: dependencies)
        await model.bootstrap()
        let taskID = try #require(model.pendingTasks.first?.id)
        let date = Date(timeIntervalSince1970: Date().timeIntervalSince1970.rounded() + 3600)
        #expect(await model.setReminder(taskID: taskID, date: date) == .saved)
        let previousID = try #require(scheduler.scheduled.first)

        let result = await model.setReminder(taskID: taskID, date: date.addingTimeInterval(1800))
        let replacementID = try #require(scheduler.scheduled.last)
        let stored = await dependencies.localStore.load(mode: .sample)
        #expect(result == .rejected("Couldn't save the reminder. Try again."))
        #expect(replacementID != previousID)
        #expect(scheduler.cancelled == [replacementID])
        #expect(model.reminderDate(for: taskID) == date)
        #expect(stored.reminderNotificationIDs?[taskID] == previousID)
    }

    @MainActor
    @Test func coldClearCancelsPersistedSampleNotificationOnly() async throws {
        let scheduler = TestReminderScheduler()
        scheduler.immediateOutcome = .scheduled
        let dependencies = try testDependencies(scheduler: scheduler)
        let model = AppModel(dependencies: dependencies)
        await model.bootstrap()
        let taskID = try #require(model.pendingTasks.first?.id)
        let date = Date(timeIntervalSince1970: Date().timeIntervalSince1970.rounded() + 3600)
        #expect(await model.setReminder(taskID: taskID, date: date) == .saved)
        let sampleID = try #require(scheduler.scheduled.first)
        await model.switchMode(to: .live)
        #expect(await model.setReminder(taskID: taskID, date: date) == .saved)
        let liveID = try #require(scheduler.scheduled.last)
        await model.switchMode(to: .sample)

        let coldModel = AppModel(dependencies: dependencies)
        #expect(coldModel.reminderDate(for: taskID) == nil)
        await coldModel.clearLocalData()

        let sample = await dependencies.localStore.load(mode: .sample)
        let live = await dependencies.localStore.load(mode: .live)
        #expect(sample.reminders.isEmpty)
        #expect(live.reminderNotificationIDs?[taskID] == liveID)
        #expect(scheduler.cancelled == [sampleID])
    }

    @MainActor
    private func testDependencies(
        scheduler: TestReminderScheduler = TestReminderScheduler(),
        calendar: RecordingCalendar = RecordingCalendar(),
        fileManager: FileManager = .default,
        writeState: @escaping @Sendable (Data, URL) throws -> Void = { try $0.write(to: $1, options: .atomic) }
    ) throws -> AppDependencies {
        let name = "altreview-tests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(name, isDirectory: true)
        let store = LocalStore(baseDirectory: directory, fileManager: fileManager, writeState: writeState)
        return AppDependencies(localStore: store, reminderScheduler: scheduler, calendarExporter: calendar, defaults: defaults)
    }
}

private final class RemovalDeniedFileManager: FileManager, @unchecked Sendable {
    override func removeItem(at _: URL) throws {
        throw CocoaError(.fileWriteNoPermission)
    }
}

@MainActor
private final class RecordingCalendar: CalendarExporting {
    var start: Date?

    func exportReminder(date: Date) async -> CalendarExportOutcome {
        start = date
        return .saved
    }
}

@MainActor
private final class TestReminderScheduler: ReminderScheduling {
    private let barrier = AsyncStream<Void>.makeStream()
    var started: AsyncStream<Void> { barrier.stream }
    var delay = false
    var immediateOutcome: ReminderScheduleOutcome = .permissionDenied
    var finish: CheckedContinuation<ReminderScheduleOutcome, Never>?
    var scheduled: [String] = []
    var cancelled: [String] = []

    func scheduleReminder(identifier: String, date _: Date) async -> ReminderScheduleOutcome {
        scheduled.append(identifier)
        guard delay else { return immediateOutcome }
        return await withCheckedContinuation { continuation in
            finish = continuation
            barrier.continuation.yield()
        }
    }

    func cancelReminder(identifier: String) {
        cancelled.append(identifier)
    }
}
