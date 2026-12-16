import SwiftUI

/// Themed sheet scaffold with cancel, title, scrollable content, and confirm footer.
public struct ThemedSheetScaffold<Content: View>: View {
    /// Sheet title.
    private let title: String
    /// Cancel action.
    private let onCancel: () -> Void
    /// Optional confirm action.
    private let onConfirm: (() -> Void)?
    /// Confirm button title.
    private let confirmTitle: String
    /// Whether the confirm button is enabled.
    private let confirmEnabled: Bool
    /// Whether the confirm button is loading.
    private let isLoading: Bool
    /// Sheet content.
    private let content: Content
    /// Active theme from the environment.
    @Environment(\.theme) private var theme

    /// Creates a themed sheet scaffold.
    public init( // swiftlint:disable:this function_parameter_count - reason: spec section 5 fixes the seven-parameter sheet scaffold signature
        title: String,
        onCancel: @escaping () -> Void,
        onConfirm: (() -> Void)?,
        confirmTitle: String,
        confirmEnabled: Bool,
        isLoading: Bool,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.onCancel = onCancel
        self.onConfirm = onConfirm
        self.confirmTitle = confirmTitle
        self.confirmEnabled = confirmEnabled
        self.isLoading = isLoading
        self.content = content()
    }

    /// The sheet layout.
    public var body: some View {
        VStack(spacing: 0) {
            header
            Divider().overlay(theme.palette.line)
            ScrollView {
                content
                    .padding(.horizontal, theme.layout.contentInset)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            footer
        }
        .background(theme.palette.sheetBackground)
    }

    /// Header with cancel and centered title.
    private var header: some View {
        ZStack {
            Text(title)
                .font(theme.typography.font(for: .sheetTitle))
                .tracking(theme.typography.tracking(for: .sheetTitle))
                .foregroundStyle(theme.palette.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 72)
            HStack {
                Button(action: onCancel) {
                    Text("Cancel")
                        .font(theme.typography.font(for: .button))
                        .foregroundStyle(theme.palette.accentText)
                        .padding(.horizontal, 8)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Cancel")
                Spacer()
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .frame(minHeight: 52)
    }

    /// Optional confirm footer.
    @ViewBuilder
    private var footer: some View {
        if let onConfirm {
            VStack(spacing: 0) {
                Divider().overlay(theme.palette.line)
                ThemedButton(
                    title: confirmTitle,
                    systemImage: nil,
                    style: .save,
                    isLoading: isLoading,
                    isEnabled: confirmEnabled && !isLoading,
                    action: onConfirm
                )
                .padding(.horizontal, theme.layout.contentInset)
                .padding(.top, 12)
                .padding(.bottom, 8)
            }
        }
    }
}
