import AltReviewKit
import Foundation

/// Dependencies injected into the application model.
@MainActor
struct AppDependencies {
    /// An optional prebuilt service, used by tests and previews.
    var service: (any AltReviewService)?
    /// The local JSON store.
    var localStore: LocalStore
    /// The reminder notification scheduler.
    var reminderScheduler: any ReminderScheduling
    /// The calendar exporter.
    var calendarExporter: any CalendarExporting
    /// Preferences storage for mode selection.
    var defaults: UserDefaults

    /// Creates dependencies with device-backed defaults.
    init(
        service: (any AltReviewService)? = nil,
        localStore: LocalStore = LocalStore(),
        reminderScheduler: any ReminderScheduling = DeviceReminderScheduler(),
        calendarExporter: any CalendarExporting = DeviceCalendarExporter(),
        defaults: UserDefaults = .standard
    ) {
        self.service = service
        self.localStore = localStore
        self.reminderScheduler = reminderScheduler
        self.calendarExporter = calendarExporter
        self.defaults = defaults
    }

    /// Creates a mode-specific service with persistent sample replies.
    func makeService(mode: AppMode) -> any AltReviewService {
        AltReviewServiceFactory.make(mode: mode, sampleRepliesFile: localStore.sampleRepliesFile)
    }
}
