import AltReviewKit
import SwiftUI

/// Shows the outcome of a confirmed action and distinguishes sample receipts.
struct WriteReceiptView: View {
    /// The recorded receipt.
    let receipt: WriteReceipt
    /// Closes the completed flow.
    let onComplete: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Receipt content and its completion action.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(theme.palette.success)
                    .accessibilityHidden(true)
                Text(receipt.isMock ? "Mock receipt recorded" : "Confirmed")
                    .font(theme.typography.title)
                    .foregroundStyle(theme.palette.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text(SafeContent.plainText(receipt.message))
                    .font(theme.typography.body)
                    .foregroundStyle(theme.palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if receipt.isMock {
                    Text("Nothing was sent to OpenReview. This is a synthetic sample receipt.")
                        .font(theme.typography.footnote)
                        .foregroundStyle(theme.palette.textPrimary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(theme.palette.surfaceSecondary, in: RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius))
                }
                details
                AppButton(title: "Done", action: onComplete)
            }
            .padding(.horizontal, theme.layout.contentInset)
            .padding(.vertical, 24)
        }
    }

    /// The destination, audience, identifier and acceptance time.
    private var details: some View {
        VStack(alignment: .leading, spacing: 10) {
            detail("Destination", value: receipt.destination)
            detail("Audience", value: "\(receipt.audience.displayName): \(receipt.audience.detail)")
            detail("Receipt", value: receipt.id)
            detail("Accepted", value: receipt.acceptedAt.formatted(date: .abbreviated, time: .shortened))
        }
        .padding(theme.layout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius))
    }

    /// A labeled receipt value.
    private func detail(_ label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(theme.typography.meta)
                .foregroundStyle(theme.palette.textMuted)
                .textCase(.uppercase)
            Text(SafeContent.plainText(value))
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.palette.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
