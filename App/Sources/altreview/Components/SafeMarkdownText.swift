import SwiftUI
import UIKit

/// Renders sanitized inline Markdown with guarded HTTPS link opening.
struct SafeMarkdownText: View {
    /// The untrusted text to render.
    let text: String
    /// The font used for the rendered text.
    let font: Font
    /// The text color.
    let color: Color
    /// A pending external link awaiting confirmation.
    @State private var pendingURL: URL?
    /// Whether the link confirmation alert is showing.
    @State private var showLinkConfirmation = false

    /// Renders the sanitized attributed text.
    var body: some View {
        Text(SafeContent.attributedMarkdown(text))
            .font(font)
            .foregroundStyle(color)
            .textSelection(.enabled)
            .environment(\.openURL, OpenURLAction { url in
                guard SafeContent.isSafeExternalURL(url) else {
                    return .discarded
                }
                pendingURL = url
                showLinkConfirmation = true
                return .handled
            })
            .alert("Open external link?", isPresented: $showLinkConfirmation) {
                Button("Cancel", role: .cancel) {
                    pendingURL = nil
                }
                Button("Open") {
                    if let pendingURL {
                        UIApplication.shared.open(pendingURL)
                    }
                    pendingURL = nil
                }
            } message: {
                Text(pendingURL?.host ?? "This link opens outside altreview.")
            }
    }
}
