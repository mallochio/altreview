import AltReviewKit
import SwiftUI

/// Draws the original altreview page-and-check brand mark.
struct BrandMarkView: View {
    /// The mark's side length in points.
    let size: CGFloat
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The page outline path scaled to the mark size.
    private var pagePath: Path {
        var path = Path()
        path.move(to: CGPoint(x: 9, y: 7.5))
        path.addLine(to: CGPoint(x: 18.2, y: 7.5))
        path.addLine(to: CGPoint(x: 23, y: 12.3))
        path.addLine(to: CGPoint(x: 23, y: 24.5))
        path.addLine(to: CGPoint(x: 9, y: 24.5))
        path.closeSubpath()
        return path.applying(CGAffineTransform(scaleX: size / 32, y: size / 32))
    }

    /// The folded page corner path scaled to the mark size.
    private var foldPath: Path {
        var path = Path()
        path.move(to: CGPoint(x: 18.2, y: 7.5))
        path.addLine(to: CGPoint(x: 18.2, y: 12.3))
        path.addLine(to: CGPoint(x: 23, y: 12.3))
        return path.applying(CGAffineTransform(scaleX: size / 32, y: size / 32))
    }

    /// The review check path scaled to the mark size.
    private var checkPath: Path {
        var path = Path()
        path.move(to: CGPoint(x: 12.4, y: 17.3))
        path.addLine(to: CGPoint(x: 14.9, y: 19.8))
        path.addLine(to: CGPoint(x: 19.7, y: 14.7))
        return path.applying(CGAffineTransform(scaleX: size / 32, y: size / 32))
    }

    /// The mark stroke style.
    private var stroke: StrokeStyle {
        StrokeStyle(lineWidth: size * 0.0625, lineCap: .round, lineJoin: .round)
    }

    /// Renders the mark using the active theme's brand colors.
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.3125, style: .continuous)
                .fill(theme.palette.markBackground)
            pagePath.stroke(theme.palette.markInk, style: stroke)
            foldPath.stroke(theme.palette.markInk, style: stroke)
            checkPath.stroke(theme.palette.markAccent, style: stroke)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Renders the altreview mark and wordmark.
struct BrandWordmarkView: View {
    /// The mark side length.
    var markSize: CGFloat = 30
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The mark and wordmark arranged horizontally.
    var body: some View {
        HStack(spacing: 8) {
            BrandMarkView(size: markSize)
            Text("altreview")
                .font(theme.typography.wordmark)
                .foregroundStyle(theme.palette.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("altreview")
        .accessibilityAddTraits(.isHeader)
    }
}

/// Shows the explicit sample or live data mode.
struct AppModeBadge: View {
    /// The current data mode.
    let mode: AppMode
    /// Whether to use compact caption typography.
    var compact = false
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The label shown for the mode.
    private var label: String {
        mode == .sample ? "Sample mode · synthetic data" : "Live · read-only"
    }

    /// The VoiceOver label for the mode.
    private var accessibilityText: String {
        mode == .sample ? "Sample mode, synthetic data only" : "Live mode, read only"
    }

    /// The badge background color.
    private var background: Color {
        mode == .sample ? theme.palette.highlight : theme.palette.accent
    }

    /// The badge foreground color.
    private var foreground: Color {
        mode == .sample ? theme.palette.highlightForeground : theme.palette.accentForeground
    }

    /// Renders the mode badge.
    var body: some View {
        Text(label)
            .font(compact ? theme.typography.caption : theme.typography.statusPill)
            .foregroundStyle(foreground)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(background, in: Capsule())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityText)
    }
}

/// Displays a transient themed toast message.
struct AppToastView: View {
    /// The message to display.
    let message: ToastMessage
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The SF Symbol for the toast style.
    private var symbolName: String {
        switch message.style {
        case .info: "info.circle.fill"
        case .success: "checkmark.circle.fill"
        case .error: "exclamationmark.triangle.fill"
        }
    }

    /// Renders the toast pill.
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbolName)
                .accessibilityHidden(true)
            Text(message.text)
                .font(theme.typography.footnote)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(theme.palette.toastForeground)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(theme.palette.toastBackground, in: Capsule())
        .shadow(
            color: theme.layout.floatingShadowColor,
            radius: theme.layout.floatingShadowRadius,
            y: theme.layout.floatingShadowY
        )
        .accessibilityElement(children: .combine)
        .onAppear {
            AccessibilityNotification.Announcement(message.text).post()
        }
    }
}
