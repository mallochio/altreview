import EventKit
import Foundation

/// Exports a generic one-hour reminder event to the system calendar.
@MainActor
protocol CalendarExporting: AnyObject {
    /// Adds a private event at the supplied deadline.
    func exportReminder(date: Date) async -> CalendarExportOutcome
}

/// EventKit-backed exporter using write-only calendar access.
@MainActor
final class DeviceCalendarExporter: CalendarExporting {
    /// Creates an exporter.
    init() {}

    /// Writes one generic event with a 15-minute display alarm.
    func exportReminder(date: Date) async -> CalendarExportOutcome {
        let store = EKEventStore()
        do {
            let granted = try await store.requestWriteOnlyAccessToEvents()
            guard granted else {
                return .permissionDenied
            }
            guard let calendar = store.defaultCalendarForNewEvents else {
                return .failed("No calendar is available for events.")
            }
            let event = EKEvent(eventStore: store)
            event.calendar = calendar
            event.title = "altreview reminder"
            event.notes = "altreview reminder"
            event.startDate = date
            event.endDate = date.addingTimeInterval(3600)
            event.addAlarm(EKAlarm(relativeOffset: -900))
            try store.save(event, span: .thisEvent, commit: true)
            return .saved
        } catch {
            return .failed("Could not add the event to your calendar.")
        }
    }
}
