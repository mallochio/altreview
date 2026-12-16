import Foundation

/// Generates generic, content-free calendar files for reminders.
enum ICSExporter {
    /// The generic summary and description shared by calendar exports.
    static let summary = "altreview reminder"

    /// Builds an ICS document with a one-hour event and 15-minute display alarm.
    static func icsString(taskID: String, date: Date, now: Date = Date()) -> String {
        let start = format(date)
        let end = format(date.addingTimeInterval(3600))
        let stamp = format(now)
        let uid = "altreview-reminder-\(safeIdentifier(taskID))-\(Int(date.timeIntervalSince1970))@altreview.local"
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
    static func writeFile(taskID: String, date: Date, directory: URL? = nil) throws -> URL {
        let defaultRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("altreview-exports", isDirectory: true)
        let root = directory ?? defaultRoot
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let name = "altreview-reminder-\(safeIdentifier(taskID)).ics"
        let url = root.appendingPathComponent(name)
        let data = Data(icsString(taskID: taskID, date: date).utf8)
        try data.write(to: url, options: .atomic)
        return url
    }

    /// Keeps identifier characters that are safe in a filename and UID.
    static func safeIdentifier(_ value: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        let characters = value.unicodeScalars.map { scalar -> Character in
            allowed.contains(scalar) ? Character(String(scalar)) : "-"
        }
        let cleaned = String(characters).trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return cleaned.isEmpty ? "task" : String(cleaned.prefix(64))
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
