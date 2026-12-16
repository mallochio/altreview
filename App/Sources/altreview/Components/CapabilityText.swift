import AltReviewKit
import SwiftUI

/// Human-readable labels and descriptions for capability states.
enum CapabilityText {
    /// A short status label for a capability state.
    static func label(for state: CapabilityState) -> String {
        switch state {
        case .supported: "Supported"
        case .localOnly: "On-device only"
        case .requiresOfficialApproval: "Requires approval"
        case .unsupported: "Unsupported"
        }
    }

    /// A full description for a capability state.
    static func description(for state: CapabilityState) -> String {
        switch state {
        case .supported:
            "Available in the current mode."
        case let .localOnly(note):
            note
        case let .requiresOfficialApproval(reason):
            reason
        case let .unsupported(reason):
            reason
        }
    }

    /// An SF Symbol name for a capability state.
    static func symbol(for state: CapabilityState) -> String {
        switch state {
        case .supported: "checkmark.circle.fill"
        case .localOnly: "iphone"
        case .requiresOfficialApproval: "lock.fill"
        case .unsupported: "minus.circle"
        }
    }

    /// A color for a capability state.
    static func color(for state: CapabilityState, theme: Theme) -> Color {
        switch state {
        case .supported: theme.palette.success
        case .localOnly: theme.palette.accentText
        case .requiresOfficialApproval: theme.palette.danger
        case .unsupported: theme.palette.textMuted
        }
    }
}

/// A centered loading state with an accessible label.
struct LoadingStateView: View {
    /// The label describing what is loading.
    let label: String
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the loading indicator.
    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(theme.palette.accent)
            Text(label)
                .font(theme.typography.footnote)
                .foregroundStyle(theme.palette.textSecondary)
        }
        .frame(maxWidth: .infinity, minHeight: 160)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(label))
    }
}

/// A centered error state with a retry action.
struct ErrorStateView: View {
    /// The state title.
    let title: String
    /// The error detail.
    let message: String
    /// The retry button title.
    var retryTitle = "Try again"
    /// Runs the retry action.
    let onRetry: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the error state.
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(theme.palette.danger)
                .accessibilityHidden(true)
            Text(title)
                .font(theme.typography.title)
                .foregroundStyle(theme.palette.textPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(theme.typography.footnote)
                .foregroundStyle(theme.palette.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            AppButton(title: retryTitle, style: .secondary, action: onRetry)
                .frame(maxWidth: 240)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

/// A centered empty state with an optional action.
struct EmptyStateView: View {
    /// The state title.
    let title: String
    /// The explanatory message.
    let message: String
    /// An optional action title.
    var actionTitle: String?
    /// Runs the optional action.
    var action: (() -> Void)?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the empty state.
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "book.closed")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(theme.palette.accentText)
                .accessibilityHidden(true)
            Text(title)
                .font(theme.typography.title)
                .foregroundStyle(theme.palette.textPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(theme.typography.footnote)
                .foregroundStyle(theme.palette.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let actionTitle, let action {
                AppButton(title: actionTitle, style: .primary, action: action)
                    .frame(maxWidth: 260)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

/// A gated capability state explaining why a feature is unavailable.
struct GateStateView: View {
    /// The state title.
    let title: String
    /// The capability state to explain.
    let state: CapabilityState
    /// An optional retry action.
    var onRetry: (() -> Void)?
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the gate state.
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: CapabilityText.symbol(for: state))
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(CapabilityText.color(for: state, theme: theme))
                .accessibilityHidden(true)
            Text(title)
                .font(theme.typography.title)
                .foregroundStyle(theme.palette.textPrimary)
                .multilineTextAlignment(.center)
            Text(CapabilityText.label(for: state))
                .font(theme.typography.statusPill)
                .foregroundStyle(CapabilityText.color(for: state, theme: theme))
                .textCase(.uppercase)
            Text(CapabilityText.description(for: state))
                .font(theme.typography.footnote)
                .foregroundStyle(theme.palette.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let onRetry {
                AppButton(title: "Try again", style: .secondary, action: onRetry)
                    .frame(maxWidth: 240)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .accessibilityElement(children: .contain)
    }
}
