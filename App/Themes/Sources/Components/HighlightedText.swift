import Foundation
import SwiftUI

/// Text with a highlighter background used by Margin gists.
struct HighlightedText: View {
    /// Plain text content.
    let text: String
    /// Font applied to the text.
    let font: Font
    /// Letter spacing in points.
    let tracking: CGFloat
    /// Extra line spacing in points.
    let lineSpacing: CGFloat
    /// Highlighter background color.
    let background: Color
    /// Text foreground color.
    let foreground: Color

    /// The highlighted text.
    var body: some View {
        Text(attributedText)
            .font(font)
            .foregroundStyle(foreground)
            .tracking(tracking)
            .lineSpacing(lineSpacing)
    }

    /// Attributed text carrying the highlighter background.
    private var attributedText: AttributedString {
        var attributed = AttributedString(text)
        attributed.backgroundColor = background
        return attributed
    }
}
