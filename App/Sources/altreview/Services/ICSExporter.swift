import Foundation

/// Generates generic, content-free calendar files for reminders.
enum ICSExporter {
    /// The generic summary and description shared by calendar exports.
    static let summary = "altreview reminder"

    /// Builds an ICS document with a one-hour event and 15-minute display alarm.
    static func icsString(exportID: UUID, date: Date, now: Date = Date()) -> String {
        let start = format(date)
        let end = format(date.addingTimeInterval(3600))
        let stamp = format(now)
        let uid = "altreview-reminder-\(exportID.uuidString)-\(Int(date.timeIntervalSince1970))@altreview.local"
        return [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "PRODID:-//altreview//Reader//EN",
            "CALSCALE:GREGORIAN",
            "BEGIN:VEVENT",
            "UID:\(uid)",
            "DTSTAMP:\(stamp)",
            "DTSTART:\(start)",
            "DTEND:\(end)",
            "SUMMARY:\(summary)",
            "DESCRIPTION:\(summary)",
            "BEGIN:VALARM",
            "ACTION:DISPLAY",
            "TRIGGER:-PT15M",
            "DESCRIPTION:\(summary)",
            "END:VALARM",
            "END:VEVENT",
            "END:VCALENDAR",
        ].joined(separator: "\r\n") + "\r\n"
    }

    /// Writes an ICS file to a temporary export directory and returns its URL.
    static func writeFile(date: Date, directory: URL? = nil) throws -> URL {
        let defaultRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("altreview-exports", isDirectory: true)
        let root = directory ?? defaultRoot
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let exportID = UUID()
        let name = "altreview-reminder-\(exportID.uuidString).ics"
        let url = root.appendingPathComponent(name)
        let data = Data(icsString(exportID: exportID, date: date).utf8)
        try data.write(to: url, options: .atomic)
        return url
    }

    /// Formats a date in UTC ICS form.
    private static func format(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        return formatter.string(from: date)
    }
}
