import Foundation

/// Sanitizes untrusted paper and discussion text for safe display.
enum SafeContent {
    /// Maximum characters accepted from untrusted content before truncation.
    static let inputLimit = 120_000
    /// Maximum characters displayed after sanitization.
    static let displayLimit = 20000

    /// Produces plain display text with tags and control characters removed.
    static func plainText(_ input: String, limit: Int = displayLimit) -> String {
        let capped = String(input.prefix(inputLimit))
        let withoutTags = strippingTags(from: capped)
        let normalized = withoutControlCharacters(withoutTags).replacingOccurrences(of: "\t", with: " ")
        let collapsed = collapseNewlines(in: normalized)
        let trimmed = collapsed.trimmingCharacters(in: .whitespacesAndNewlines)
        return truncate(trimmed, limit: limit)
    }

    /// Keeps draft markup literal so the preview shows what was entered.
    static func literalText(_ input: String) -> String {
        truncate(withoutControlCharacters(String(input.prefix(inputLimit))), limit: displayLimit)
    }

    /// Removes unsafe control characters while preserving line breaks and tabs.
    private static func withoutControlCharacters(_ input: String) -> String {
        let normalized = input.replacingOccurrences(of: "\r\n", with: "\n")
        let cleaned = normalized.unicodeScalars.filter { scalar in
            scalar == "\n" || scalar == "\t" || !CharacterSet.controlCharacters.contains(scalar)
        }
        return String(String.UnicodeScalarView(cleaned))
    }

    /// Parses safe inline Markdown for display without interpreting HTML.
    static func attributedMarkdown(_ input: String, limit: Int = displayLimit) -> AttributedString {
        let text = plainText(input, limit: limit)
        let options = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .inlineOnlyPreservingWhitespace
        )
        if let attributed = try? AttributedString(markdown: text, options: options) {
            return attributed
        }
        return AttributedString(text)
    }

    /// Returns true only for HTTPS links that are safe to open externally.
    static func isSafeExternalURL(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased(), scheme == "https" else {
            return false
        }
        return url.host?.isEmpty == false
    }

    /// Removes angle-bracket tags with a bounded single pass.
    private static func strippingTags(from input: String) -> String {
        var result = String()
        result.reserveCapacity(input.count)
        var index = input.startIndex
        while index < input.endIndex {
            let character = input[index]
            if character == "<", let close = input[index...].firstIndex(of: ">") {
                index = input.index(after: close)
                continue
            }
            result.append(character)
            index = input.index(after: index)
        }
        return result
    }

    /// Collapses runs of blank lines to at most one blank line.
    private static func collapseNewlines(in input: String) -> String {
        var result = String()
        var newlineRun = 0
        for character in input {
            if character == "\n" {
                newlineRun += 1
                if newlineRun <= 2 {
                    result.append(character)
                }
            } else {
                newlineRun = 0
                result.append(character)
            }
        }
        return result
    }

    /// Truncates long text and appends a clear notice.
    private static func truncate(_ input: String, limit: Int) -> String {
        guard input.count > limit else {
            return input
        }
        let prefix = String(input.prefix(limit))
        return prefix + "\n\nContent truncated for display."
    }
}
