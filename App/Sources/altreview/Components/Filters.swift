import SwiftUI

/// A themed search field with a clear button.
struct AppSearchField: View {
    /// The search text binding.
    @Binding var text: String
    /// The placeholder shown when empty.
    let placeholder: String
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the search field.
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(theme.palette.textMuted)
                .accessibilityHidden(true)
            TextField(placeholder, text: $text)
                .font(theme.typography.field)
                .foregroundStyle(theme.palette.textPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .accessibilityLabel(Text(placeholder))
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(theme.palette.textMuted)
                        .frame(width: theme.layout.minTapTarget, height: theme.layout.minTapTarget)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text("Clear search"))
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: theme.layout.searchHeight)
        .background(
            theme.palette.fieldBackground,
            in: RoundedRectangle(cornerRadius: theme.layout.searchCornerRadius, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.searchCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: theme.layout.searchBorderWidth)
        }
    }
}

/// A selectable topic or filter chip.
struct AppTopicChip: View {
    /// The chip title.
    let title: String
    /// Whether the chip is selected.
    let isSelected: Bool
    /// The action performed on tap.
    let action: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme

    /// Renders the chip.
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(theme.typography.chip)
                .foregroundStyle(
                    isSelected
                        ? theme.palette.selectedControlForeground
                        : theme.palette.chipForeground
                )
                .padding(.horizontal, 14)
                .frame(minHeight: theme.layout.minTapTarget)
                .background(
                    isSelected ? theme.palette.selectedControlBackground : theme.palette.chipBackground,
                    in: RoundedRectangle(cornerRadius: theme.layout.chipCornerRadius, style: .continuous)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// A themed checkbox meeting the minimum tap target.
struct AppCheckbox: View {
    /// Whether the checkbox is checked.
    let isChecked: Bool
    /// The VoiceOver label.
    let accessibilityLabel: String
    /// The action performed on tap.
    let action: () -> Void
    /// The active theme.
    @Environment(\.theme) private var theme

    /// The outline shape for the active theme.
    private var shape: AnyShape {
        switch theme {
        case .margin:
            AnyShape(Circle())
        case .nocturne:
            AnyShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        case .tempo:
            AnyShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        }
    }

    /// Renders the checkbox.
    var body: some View {
        Button(action: action) {
            ZStack {
                shape
                    .fill(isChecked ? theme.palette.accent : theme.palette.surface)
                shape
                    .stroke(
                        isChecked ? theme.palette.accent : theme.palette.checkLine,
                        lineWidth: 1.6
                    )
                if isChecked {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(theme.palette.accentForeground)
                }
            }
            .frame(width: 22, height: 22)
            .frame(width: theme.layout.minTapTarget, height: theme.layout.minTapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(accessibilityLabel))
        .accessibilityValue(Text(isChecked ? "Completed" : "Not completed"))
        .accessibilityAddTraits(isChecked ? .isSelected : [])
    }
}
