import Foundation
import SwiftUI

/// Live countdown text that updates and animates only when Reduce Motion is off.
public struct CountdownText: View {
    /// Target date for the countdown.
    private let date: Date
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a countdown to a target date.
    public init(date: Date) {
        self.date = date
    }

    /// The updating countdown text.
    public var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            let text = countdownText(at: context.date)
            Text(text)
                .font(theme.typography.font(for: .mono))
                .monospacedDigit()
                .foregroundStyle(theme.palette.textPrimary)
                .contentTransition(theme.motion.numericTransition(reduceMotion: reduceMotion))
                .animation(theme.motion.numericAnimation(reduceMotion: reduceMotion), value: text)
                .accessibilityLabel(text)
        }
    }

    /// Formats the remaining time to the target date.
    private func countdownText(at now: Date) -> String {
        let remaining = date.timeIntervalSince(now)
        guard remaining > 0 else { return "Due" }
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.allowedUnits = [.day, .hour, .minute]
        formatter.maximumUnitCount = 2
        formatter.includesTimeRemainingPhrase = true
        return formatter.string(from: remaining) ?? ""
    }
}
