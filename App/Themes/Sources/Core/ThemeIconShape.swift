import SwiftUI

/// Shape used by themed icon buttons.
public enum ThemeIconShape: Sendable {
    /// Circular icon button.
    case circle
    /// Rounded rectangle icon button with an explicit corner radius.
    case roundedRectangle(radius: CGFloat)
}
