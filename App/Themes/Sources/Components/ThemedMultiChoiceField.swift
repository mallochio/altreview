import SwiftUI

/// Multiple-choice checkbox list field for venue forms.
public struct ThemedMultiChoiceField: View {
    /// Field label.
    private let title: String
    /// Available choices.
    private let options: [String]
    /// Selected choices binding.
    @Binding private var selection: Set<String>
    /// Optional help text.
    private let helpText: String?
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates a multiple-choice field.
    public init(
        title: String,
        options: [String],
        selection: Binding<Set<String>>,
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
            VStack(alignment: .leading, spacing: 2) {
                ForEach(options, id: \.self) { option in
                    ThemedCheckbox(label: option, isOn: selection.contains(option)) {
                        toggle(option)
                    }
                }
            }
        }
    }

    /// Toggles one option in the selection set.
    private func toggle(_ option: String) {
        if selection.contains(option) {
            selection.remove(option)
        } else {
            selection.insert(option)
        }
    }
}
