import SwiftUI

/// Renders the original altreview page-and-check mark.
public struct AltReviewMark: View {
    /// Rendered square size in points.
    private let size: CGFloat
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates the mark at the requested size.
    public init(size: CGFloat = 32) {
        self.size = size
    }

    /// The themed mark.
    public var body: some View {
        let scale = size / 32
        ZStack {
            RoundedRectangle(cornerRadius: 10 * scale, style: .continuous)
                .fill(theme.palette.markBackground)
            pagePath(scale: scale)
                .stroke(
                    theme.palette.markInk,
                    style: StrokeStyle(lineWidth: 1.9 * scale, lineCap: .round, lineJoin: .round)
                )
            checkPath(scale: scale)
                .stroke(
                    theme.palette.markAccent,
                    style: StrokeStyle(lineWidth: 2.1 * scale, lineCap: .round, lineJoin: .round)
                )
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    /// Folded page outline path scaled to the mark size.
    private func pagePath(scale: CGFloat) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 9 * scale, y: 7.5 * scale))
            path.addLine(to: CGPoint(x: 18.2 * scale, y: 7.5 * scale))
            path.addLine(to: CGPoint(x: 23 * scale, y: 12.3 * scale))
            path.addLine(to: CGPoint(x: 23 * scale, y: 24.5 * scale))
            path.addLine(to: CGPoint(x: 9 * scale, y: 24.5 * scale))
            path.closeSubpath()
            path.move(to: CGPoint(x: 18.2 * scale, y: 7.5 * scale))
            path.addLine(to: CGPoint(x: 18.2 * scale, y: 12.3 * scale))
            path.addLine(to: CGPoint(x: 23 * scale, y: 12.3 * scale))
        }
    }

    /// Check mark path scaled to the mark size.
    private func checkPath(scale: CGFloat) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 12.4 * scale, y: 17.3 * scale))
            path.addLine(to: CGPoint(x: 14.9 * scale, y: 19.8 * scale))
            path.addLine(to: CGPoint(x: 19.7 * scale, y: 14.7 * scale))
        }
    }
}
