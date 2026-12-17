import SwiftUI

/// Animates a screen entrance with the active theme's motion tokens.
private struct ThemeScreenEntranceModifier: ViewModifier {
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Whether the entrance has finished.
    @State private var appeared = false

    /// Creates a screen entrance modifier.
    init() {}

    /// Applies the entrance opacity, offset, and scale.
    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: entranceOffset)
            .scaleEffect(entranceScale)
            .onAppear(perform: runEntrance)
    }

    /// Vertical offset before the entrance completes.
    private var entranceOffset: CGFloat {
        guard !reduceMotion, !appeared else { return 0 }
        return theme.motion.screenEntranceOffset
    }

    /// Scale before the entrance completes.
    private var entranceScale: CGFloat {
        guard !reduceMotion, !appeared else { return 1 }
        return theme.motion.screenEntranceScale
    }

    /// Starts the entrance animation or reveals immediately under Reduce Motion.
    private func runEntrance() {
        guard !reduceMotion else {
            appeared = true
            return
        }
        withAnimation(theme.motion.screenAnimation(reduceMotion: false)) {
            appeared = true
        }
    }
}

public extension View {
    /// Applies the active theme's screen entrance respecting Reduce Motion.
    func themeScreenEntrance() -> some View {
        modifier(ThemeScreenEntranceModifier())
    }
}
