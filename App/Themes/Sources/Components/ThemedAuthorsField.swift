import SwiftUI

/// Editable author list field for venue submission forms.
public struct ThemedAuthorsField: View {
    /// Field label.
    private let title: String
    /// Author names binding.
    @Binding private var authors: [String]
    /// Optional help text.
    private let helpText: String?
    /// Draft name being entered.
    @State private var draft = ""
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates an editable authors field.
    public init(title: String, authors: Binding<[String]>, helpText: String? = nil) {
        self.title = title
        _authors = authors
        self.helpText = helpText
    }

    /// The author editor.
    public var body: some View {
        ThemedFieldChrome(title: title, helpText: helpText, errorText: nil) {
            VStack(alignment: .leading, spacing: 8) {
                if authors.isEmpty {
                    Text("No authors added yet")
                        .font(theme.typography.font(for: .footnote))
                        .foregroundStyle(theme.palette.textMuted)
                } else {
                    ForEach(Array(authors.enumerated()), id: \.offset) { index, author in
                        authorRow(index: index, author: author)
                    }
                }
                addRow
            }
        }
    }

    /// One author row with a remove button.
    private func authorRow(index: Int, author: String) -> some View {
        HStack(spacing: 8) {
            Text(author)
                .font(theme.typography.font(for: .uiBody))
                .foregroundStyle(theme.palette.textPrimary)
            Spacer(minLength: 0)
            Button {
                authors.remove(at: index)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(theme.palette.textMuted)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(author)")
        }
        .padding(.leading, 12)
        .background(theme.palette.surface, in: rowShape)
        .overlay(rowShape.stroke(theme.palette.line, lineWidth: 1))
    }

    /// Draft input and add button.
    private var addRow: some View {
        HStack(spacing: 8) {
            TextField("Add author name", text: $draft)
                .font(theme.typography.font(for: .field))
                .foregroundStyle(theme.palette.textPrimary)
                .padding(.horizontal, 12)
                .frame(minHeight: max(theme.layout.fieldHeight, 44))
                .background(theme.palette.fieldBackground, in: rowShape)
                .overlay(rowShape.stroke(theme.palette.sheetLine, lineWidth: 1))
                .onSubmit(addAuthor)
                .accessibilityLabel("Add author name")
            Button(action: addAuthor) {
                Text("Add")
                    .font(theme.typography.font(for: .button))
                    .foregroundStyle(trimmedDraft.isEmpty ? theme.palette.textMuted : theme.palette.accentText)
                    .padding(.horizontal, 12)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .disabled(trimmedDraft.isEmpty)
        }
    }

    /// Trimmed draft author name.
    private var trimmedDraft: String {
        draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Appends the trimmed draft when non-empty.
    private func addAuthor() {
        let name = trimmedDraft
        guard !name.isEmpty else { return }
        authors.append(name)
        draft = ""
    }

    /// Rounded row shape.
    private var rowShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.layout.fieldCornerRadius, style: .continuous)
    }
}
