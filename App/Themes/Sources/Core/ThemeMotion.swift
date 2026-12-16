import SwiftUI

/// Native SwiftUI motion tokens for one altreview theme.
public struct ThemeMotion: Sendable {
    /// Duration of the screen entrance.
    let screenEnterDuration: Double
    /// Vertical travel of the screen entrance.
    let screenEnterOffset: CGFloat
    /// Initial scale of the screen entrance.
    let screenEnterScale: CGFloat
    /// Spring bounce of the screen entrance; zero uses ease-out.
    let screenEnterBounce: CGFloat
    /// Duration of press feedback.
    let pressDuration: Double
    /// Scale applied to pressed primary controls.
    let pressScale: CGFloat
    /// Scale applied to pressed icon controls.
    let iconPressScale: CGFloat
    /// Duration of the tab indicator spring.
    let tabDuration: Double
    /// Bounce of the tab indicator spring.
    let tabBounce: CGFloat
    /// Duration of the toast spring.
    let toastDuration: Double
    /// Bounce of the toast spring.
    let toastBounce: CGFloat
    /// Duration of the sheet animation.
    let sheetDuration: Double
    /// Duration of the theme crossfade.
    let themeSwitchDuration: Double
    /// Duration of numeric content transitions.
    let numericDuration: Double

    /// Animation for a screen entrance; nil when Reduce Motion is on.
    public func screenAnimation(reduceMotion: Bool) -> Animation? {
        guard !reduceMotion else { return nil }
        if screenEnterBounce > 0 {
            return .bouncy(duration: screenEnterDuration, extraBounce: screenEnterBounce)
        }
        return .easeOut(duration: screenEnterDuration)
    }

    /// Transition for a screen entrance; identity when Reduce Motion is on.
    public func screenTransition(reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .identity }
        let insertion = AnyTransition.opacity
            .combined(with: .offset(x: 0, y: screenEnterOffset))
            .combined(with: .scale(scale: screenEnterScale))
        return .asymmetric(insertion: insertion, removal: .opacity)
    }

    /// Animation for press feedback; nil when Reduce Motion is on.
    public func pressAnimation(reduceMotion: Bool) -> Animation? {
        guard !reduceMotion else { return nil }
        return .easeOut(duration: pressDuration)
    }

    /// Animation for the toast; nil when Reduce Motion is on.
    public func toastAnimation(reduceMotion: Bool) -> Animation? {
        guard !reduceMotion else { return nil }
        return .bouncy(duration: toastDuration, extraBounce: toastBounce)
    }

    /// Animation for sheets; nil when Reduce Motion is on.
    public func sheetAnimation(reduceMotion: Bool) -> Animation? {
        guard !reduceMotion else { return nil }
        return .smooth(duration: sheetDuration)
    }

    /// Animation for the tab indicator; nil when Reduce Motion is on.
    public func tabAnimation(reduceMotion: Bool) -> Animation? {
        guard !reduceMotion else { return nil }
        return .snappy(duration: tabDuration, extraBounce: tabBounce)
    }

    /// Animation for numeric text changes; nil when Reduce Motion is on.
    public func numericAnimation(reduceMotion: Bool) -> Animation? {
        guard !reduceMotion else { return nil }
        return .easeOut(duration: numericDuration)
    }

    /// Transition for numeric text; identity when Reduce Motion is on.
    public func numericTransition(reduceMotion: Bool) -> ContentTransition {
        reduceMotion ? .identity : .numericText()
    }

    /// Transition for the toast; identity when Reduce Motion is on.
    public func toastTransition(reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .identity }
        let insertion = AnyTransition.opacity
            .combined(with: .offset(x: 0, y: 12))
            .combined(with: .scale(scale: 0.96))
        return .asymmetric(insertion: insertion, removal: .opacity)
    }

    /// Duration used to crossfade themes.
    public var themeSwitchAnimation: Animation {
        .easeInOut(duration: themeSwitchDuration)
    }

    /// Scale used by primary button press feedback.
    public var primaryPressScale: CGFloat { pressScale }
    /// Scale used by icon button press feedback.
    public var iconButtonPressScale: CGFloat { iconPressScale }
    /// Vertical travel used by the screen entrance transition.
    public var screenEntranceOffset: CGFloat { screenEnterOffset }
    /// Initial scale used by the screen entrance transition.
    public var screenEntranceScale: CGFloat { screenEnterScale }
}
