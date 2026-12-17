import SwiftUI

/// Describes one custom font role including its Dynamic Type anchor.
public struct ThemeFontSpec: Sendable {
    /// PostScript name of the bundled font face.
    public let name: String
    /// Point size at the default Dynamic Type setting.
    public let size: CGFloat
    /// System text style used to scale the font with Dynamic Type.
    public let relativeTo: Font.TextStyle
    /// Letter spacing expressed in em units.
    public let trackingEm: CGFloat
    /// Line height multiple used to derive extra line spacing.
    public let lineHeightMultiple: CGFloat

    /// Creates a font specification for one semantic role.
    public init(
        name: String,
        size: CGFloat,
        relativeTo: Font.TextStyle,
        trackingEm: CGFloat,
        lineHeightMultiple: CGFloat
    ) {
        self.name = name
        self.size = size
        self.relativeTo = relativeTo
        self.trackingEm = trackingEm
        self.lineHeightMultiple = lineHeightMultiple
    }

    /// SwiftUI font scaled through Dynamic Type.
    public var font: Font {
        Font.custom(name, size: size, relativeTo: relativeTo)
    }

    /// Letter spacing in points for the default size.
    public var tracking: CGFloat {
        size * trackingEm
    }

    /// Additional line spacing in points for multiline text.
    public var lineSpacing: CGFloat {
        guard lineHeightMultiple > 1 else { return 0 }
        return size * (lineHeightMultiple - 1) * 0.72
    }
}
