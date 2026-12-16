import SwiftUI

/// Renders the themed canvas and Nocturne's ambient top glow.
public struct ThemeBackgroundView: View {
    /// Theme whose background is rendered.
    private let theme: Theme

    /// Creates a background view for the given theme.
    public init(theme: Theme) {
        self.theme = theme
    }

    /// The themed background.
    public var body: some View {
        ZStack(alignment: .top) {
            theme.palette.background
            if theme == .nocturne {
                RadialGradient(
                    colors: [theme.palette.accent.opacity(0.075), theme.palette.background.opacity(0)],
                    center: .top,
                    startRadius: 0,
                    endRadius: 360
                )
                .frame(maxHeight: 460)
            }
        }
        .ignoresSafeArea()
    }
}
