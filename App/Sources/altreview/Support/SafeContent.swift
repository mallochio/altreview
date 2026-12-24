import Foundation

/// Sanitizes untrusted paper and discussion text for safe display.
enum SafeContent {
    /// Maximum characters accepted from untrusted content before truncation.
    static let inputLimit = 120_000
    /// Maximum characters displayed after sanitization.
    static let displayLimit = 20000

    /// Produces plain display text with tags and control characters removed.
    static func plainText(_ input: String, limit: Int = displayLimit) -> String {
        let visible = visibleScalars(of: input.prefix(inputLimit), keepingTabs: false)
        let collapsed = collapseNewlines(in: strippingTags(from: visible))
        let trimmed = String(collapsed).trimmingCharacters(in: .whitespacesAndNewlines)
        return truncate(trimmed, limit: limit)
    }

    /// Keeps draft markup literal so the preview shows what was entered.
    static func literalText(_ input: String) -> String {
        let visible = visibleScalars(of: input.prefix(inputLimit), keepingTabs: true)
        return truncate(String(String.UnicodeScalarView(visible)), limit: displayLimit)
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

    /// Drops control and format scalars except line breaks and tabs, optionally turning tabs into spaces.
    private static func visibleScalars(of input: Substring, keepingTabs: Bool) -> [Unicode.Scalar] {
        var scalars: [Unicode.Scalar] = []
        scalars.reserveCapacity(input.utf8.count)
        for scalar in input.unicodeScalars {
            if scalar == "\t" {
                scalars.append(keepingTabs ? scalar : " ")
            } else if scalar == "\n" || !isControl(scalar) {
                scalars.append(scalar)
            }
        }
        return scalars
    }

    /// Matches `CharacterSet.controlCharacters`, skipping the set lookup for ASCII.
    private static func isControl(_ scalar: Unicode.Scalar) -> Bool {
        if scalar.isASCII {
            return scalar.value < 0x20 || scalar.value == 0x7F
        }
        return CharacterSet.controlCharacters.contains(scalar)
    }

    /// Removes tags, comments, and autolinks in one linear pass while keeping a bare `<` as text.
    ///
    /// A `<` opens a tag only when a letter, `/`, `!`, or `?` follows it and a `>` closes it later,
    /// which is what both HTML and CommonMark require. A space replaces a tag that directly follows a
    /// kept `<`, so removing the tag cannot join that `<` to the text after it.
    private static func strippingTags(from scalars: [Unicode.Scalar]) -> String.UnicodeScalarView {
        var result = String.UnicodeScalarView()
        var nextClose = -1
        var index = 0
        while index < scalars.count {
            let scalar = scalars[index]
            if scalar == "<", index + 1 < scalars.count, opensTag(scalars[index + 1]) {
                if nextClose < index {
                    nextClose = scalars[(index + 1)...].firstIndex(of: ">") ?? scalars.count
                }
                if nextClose < scalars.count {
                    if result.last == "<" {
                        result.append(" ")
                    }
                    index = nextClose + 1
                    continue
                }
            }
            result.append(scalar)
            index += 1
        }
        return result
    }

    /// Returns whether a `<` followed by this scalar can start a tag, comment, or autolink.
    private static func opensTag(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar {
        case "a" ... "z", "A" ... "Z", "/", "!", "?":
            true
        default:
            false
        }
    }

    /// Collapses runs of blank lines to at most one blank line.
    private static func collapseNewlines(in input: String.UnicodeScalarView) -> String.UnicodeScalarView {
        var result = String.UnicodeScalarView()
        var newlineRun = 0
        for scalar in input {
            newlineRun = scalar == "\n" ? newlineRun + 1 : 0
            if newlineRun <= 2 {
                result.append(scalar)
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
