@testable import altreview
import Foundation
import Testing

struct CalendarExportTests {
    @Test func exportsPrivateOneHourReminder() throws {
        let start = try #require(ISO8601DateFormatter().date(from: "2026-12-16T09:25:00Z"))
        let event = ICSExporter.icsString(taskID: "sample-42", date: start, now: start.addingTimeInterval(-60))
        let lines = event.components(separatedBy: "\r\n")
        #expect(lines.filter { $0 == "BEGIN:VEVENT" }.count == 1)
        #expect(lines.contains("DTSTART:20261216T092500Z"))
        #expect(lines.contains("DTEND:20261216T102500Z"))
        #expect(lines.contains("DTSTAMP:20261216T092400Z"))
        #expect(lines.contains("PRODID:-//altreview//Reader//EN"))
        #expect(lines.filter { $0.hasPrefix("SUMMARY:") } == ["SUMMARY:altreview reminder"])
        #expect(lines.filter { $0.hasPrefix("DESCRIPTION:") } == ["DESCRIPTION:altreview reminder", "DESCRIPTION:altreview reminder"])
        #expect(lines.contains("ACTION:DISPLAY"))
        #expect(lines.contains("TRIGGER:-PT15M"))
    }
}
