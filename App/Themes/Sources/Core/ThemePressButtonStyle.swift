import SwiftUI

/// Scales and dims a button label while pressed, respecting Reduce Motion.
public struct ThemePressButtonStyle: ButtonStyle {
    /// Scale applied while pressed.
    private let scale: CGFloat
    /// Animation used for press feedback.
    private let animation: Animation?

    /// Creates a press style with a scale and animation.
    public init(scale: CGFloat, animation: Animation?) {
        self.scale = scale
        self.animation = animation
    }

    /// Builds the styled button label.
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(animation, value: configuration.isPressed)
    }
}

/// Tints a row background while pressed, respecting Reduce Motion.
public struct ThemeRowButtonStyle: ButtonStyle {
    /// Background tint shown while pressed.
    private let tint: Color
    /// Scale applied while pressed.
    private let scale: CGFloat
    /// Animation used for press feedback.
    private let animation: Animation?

    /// Creates a row press style with tint, scale, and animation.
    public init(tint: Color, scale: CGFloat, animation: Animation?) {
        self.tint = tint
        self.scale = scale
        self.animation = animation
    }

    /// Builds the styled row label.
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? tint : Color.clear)
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(animation, value: configuration.isPressed)
    }
}
