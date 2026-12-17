import SwiftUI

/// Single-choice radio list field for venue forms and audience selection.
public struct ThemedSingleChoiceField: View {
    /// Field label.
    private let title: String
    /// Available choices.
    private let options: [String]
    /// Currently selected choice.
    @Binding private var selection: String?
    /// Optional help text.
    private let helpText: String?
    /// Active theme from the environment.
    @Environment(\.theme) private var theme
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a single-choice field.
    public init(
        title: String,
        options: [String],
        selection: Binding<String?>,
        helpText: String? = nil
    ) {
        self.title = title
        self.options = options
        _selection = selection
        self.helpText = helpText
    }

    /// The choice list.
    public var body: some View {
        ThemedFieldChrome(title: title, helpText: helpText, errorText: nil) {
            VStack(spacing: 8) {
                ForEach(options, id: \.self) { option in
                    choiceRow(option)
                }
            }
        }
    }

    /// One selectable row.
    private func choiceRow(_ option: String) -> some View {
        let selected = selection == option
        return Button {
            selection = option
        } label: {
            HStack(spacing: 10) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(selected ? theme.palette.accent : theme.palette.textMuted)
                    .accessibilityHidden(true)
                Text(option)
                    .font(theme.typography.font(for: .uiBody))
                    .foregroundStyle(theme.palette.textPrimary)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: max(theme.layout.minTapTarget, 44))
            .background(theme.palette.surface, in: shape)
            .overlay(shape.stroke(selected ? theme.palette.accent : theme.palette.line, lineWidth: selected ? 1.5 : 1))
            .contentShape(shape)
        }
        .buttonStyle(ThemePressButtonStyle(
            scale: reduceMotion ? 1 : 0.985,
            animation: theme.motion.pressAnimation(reduceMotion: reduceMotion)
        ))
        .accessibilityLabel(option)
        .accessibilityValue(selected ? "Selected" : "Not selected")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /// Rounded choice row shape.
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous)
    }
}
