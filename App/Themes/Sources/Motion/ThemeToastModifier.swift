import SwiftUI

/// Overlays a themed toast above the tab bar with Reduce Motion support.
private struct ThemeToastModifier: ViewModifier {
    /// Message shown in the toast, or nil to hide it.
    let message: String?
    /// Additional bottom inset supplied by the presenting screen.
    let bottomInset: CGFloat
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a toast modifier.
    init(message: String?, bottomInset: CGFloat) {
        self.message = message
        self.bottomInset = bottomInset
    }

    /// Adds the toast overlay and accessibility announcement.
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let message {
                    ToastView(message: message, style: .info)
                        .padding(.horizontal, theme.layout.contentInset)
                        .padding(.bottom, theme.layout.toastBottomInset + bottomInset)
                        .transition(theme.motion.toastTransition(reduceMotion: reduceMotion))
                }
            }
            .animation(theme.motion.toastAnimation(reduceMotion: reduceMotion), value: message)
            .onChange(of: message) { _, newValue in
                guard let newValue else { return }
                AccessibilityNotification.Announcement(newValue).post()
            }
    }
}

public extension View {
    /// Shows a themed toast above the tab bar and announces it to VoiceOver.
    func themeToast(_ message: String?, bottomInset: CGFloat = 0) -> some View {
        modifier(ThemeToastModifier(message: message, bottomInset: bottomInset))
    }
}
