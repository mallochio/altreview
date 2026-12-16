import SwiftUI

/// Single-line themed form field with label, help, and error states.
public struct ThemedTextField: View {
    /// Field label.
    private let title: String
    /// Text binding.
    @Binding private var text: String
    /// Placeholder shown when empty.
    private let placeholder: String
    /// Optional help text.
    private let helpText: String?
    /// Optional validation error.
    private let errorText: String?
    /// Whether the field has focus.
    @FocusState private var focused: Bool
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a single-line themed text field.
    public init(
        title: String,
        text: Binding<String>,
        placeholder: String = "",
        helpText: String? = nil,
        errorText: String? = nil
    ) {
        self.title = title
        _text = text
        self.placeholder = placeholder
        self.helpText = helpText
        self.errorText = errorText
    }

    /// The labelled field.
    public var body: some View {
        ThemedFieldChrome(title: title, helpText: helpText, errorText: errorText) {
            TextField(
                placeholder,
                text: $text,
                prompt: Text(placeholder).foregroundStyle(theme.palette.textMuted)
            )
            .font(theme.typography.font(for: .field))
            .foregroundStyle(theme.palette.textPrimary)
            .focused($focused)
            .padding(.horizontal, 12)
            .frame(minHeight: max(theme.layout.fieldHeight, 44))
            .background(theme.palette.fieldBackground, in: shape)
            .overlay(shape.stroke(borderColor, lineWidth: borderWidth))
            .overlay(focusRing)
            .animation(theme.motion.pressAnimation(reduceMotion: reduceMotion), value: focused)
            .accessibilityLabel(title)
        }
    }

    /// Rounded field shape.
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.fieldCornerRadius, style: .continuous)
    }

    /// Border tint for error, focus, and resting states.
    private var borderColor: Color {
        if errorText != nil { return theme.palette.danger }
        return focused ? theme.palette.accent : theme.palette.sheetLine
    }

    /// Border width for error, focus, and resting states.
    private var borderWidth: CGFloat {
        errorText != nil || focused ? 1.5 : 1
    }

    /// Visible focus ring while editing.
    private var focusRing: some View {
        shape
            .stroke(theme.palette.focusRing, lineWidth: 3)
            .padding(-3)
            .opacity(focused ? 1 : 0)
            .allowsHitTesting(false)
    }
}
