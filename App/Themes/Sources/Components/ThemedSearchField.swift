import SwiftUI

/// Accessible themed search field with a clear button and focus ring.
public struct ThemedSearchField: View {
    /// Search text binding.
    @Binding private var text: String
    /// Placeholder shown when the field is empty.
    private let placeholder: String
    /// Whether the field currently has focus.
    @FocusState private var focused: Bool
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a search field bound to search text.
    public init(text: Binding<String>, placeholder: String) {
        _text = text
        self.placeholder = placeholder
    }

    /// The search field content.
    public var body: some View {
        HStack(spacing: 8) {
            searchIcon
            searchInput
            if !text.isEmpty {
                clearButton
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 2)
        .frame(minHeight: max(theme.layout.searchHeight, 48))
        .background(theme.palette.surface, in: fieldShape)
        .overlay(fieldShape.stroke(borderColor, lineWidth: focused ? 1.5 : theme.layout.searchBorderWidth))
        .overlay(focusRing)
        .shadow(
            color: theme.id == .margin ? theme.layout.cardShadowColor.opacity(0.45) : .clear,
            radius: theme.id == .margin ? 14 : 0,
            y: theme.id == .margin ? 8 : 0
        )
        .animation(theme.motion.pressAnimation(reduceMotion: reduceMotion), value: focused)
    }

    /// Leading magnifying glass icon.
    private var searchIcon: some View {
        Image(systemName: "magnifyingglass")
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(focused ? theme.palette.accent : theme.palette.textMuted)
            .accessibilityHidden(true)
    }

    /// Text field input.
    private var searchInput: some View {
        TextField(
            placeholder,
            text: $text,
            prompt: Text(placeholder).foregroundStyle(theme.palette.textMuted)
        )
        .font(theme.typography.font(for: .uiBody))
        .foregroundStyle(theme.palette.textPrimary)
        .focused($focused)
        .submitLabel(.search)
        .autocorrectionDisabled()
    }

    /// Clear button that empties the search text.
    private var clearButton: some View {
        Button {
            text = ""
        } label: {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(theme.palette.textMuted)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Clear search")
    }

    /// Rounded rectangle shape matching the theme's search radius.
    private var fieldShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.searchCornerRadius, style: .continuous)
    }

    /// Border tint for focused and resting states.
    private var borderColor: Color {
        if theme == .tempo { return theme.palette.textPrimary }
        return focused ? theme.palette.accent : theme.palette.line
    }

    /// Focus ring shown around the field while editing.
    private var focusRing: some View {
        fieldShape
            .stroke(theme.palette.focusRing, lineWidth: theme == .tempo ? 4 : 3)
            .padding(theme == .tempo ? -4 : -3)
            .opacity(focused ? 1 : 0)
            .allowsHitTesting(false)
    }
}
