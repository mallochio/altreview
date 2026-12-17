import SwiftUI

/// Attachment row with document icon, detail, and optional remove action.
public struct AttachmentRow: View {
    /// File name.
    public let name: String
    /// Size, type, or requirement detail.
    public let detail: String
    /// Optional remove action.
    public let onRemove: (() -> Void)?
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// The attachment row.
    public var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(theme.palette.accentText)
                .frame(width: 40, height: 40)
                .background(theme.palette.accentSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(theme.typography.font(for: .footnote))
                    .foregroundStyle(theme.palette.textPrimary)
                    .lineLimit(1)
                Text(detail)
                    .font(theme.typography.font(for: .caption))
                    .foregroundStyle(theme.palette.textMuted)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            if let onRemove {
                ThemedIconButton(label: "Remove \(name)", systemImage: "xmark", isActive: false, action: onRemove)
            }
        }
        .padding(12)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(theme.palette.line, lineWidth: 1))
    }
}
