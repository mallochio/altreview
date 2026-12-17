import SwiftUI

/// Preview surface showing themed tokens and shared components.
public struct ThemePreviewView: View {
    /// Selected theme for the preview.
    @State private var selection: Theme
    /// Search field draft.
    @State private var searchText = ""
    /// Text field draft.
    @State private var fieldText = ""
    /// Consent toggle draft.
    @State private var consent = false

    /// Creates the preview surface in the requested theme.
    public init(theme: Theme = .margin) {
        _selection = State(initialValue: theme)
    }

    /// The preview content.
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                ThemedSearchField(text: $searchText, placeholder: "Search papers")
                chips
                cards
                formControls
                feedback
                ThemePickerView(selection: $selection)
            }
            .padding(20)
        }
        .theme(selection)
    }

    /// Wordmark and mode badge row.
    private var header: some View {
        HStack {
            WordmarkView()
            Spacer()
            ModeBadge(text: "Sample mode · synthetic data", isSample: true)
        }
    }

    /// Topic chip sample row.
    private var chips: some View {
        HStack(spacing: 8) {
            TopicChip(title: "All", isSelected: true) {}
            TopicChip(title: "Agents", isSelected: false) {}
        }
    }

    /// Gist and key-point card samples.
    private var cards: some View {
        VStack(alignment: .leading, spacing: 20) {
            GistCard(text: "Small models gain the most from careful context selection.")
            KeyPointsCard(points: [
                "Retrieval quality matters more than context length.",
                "Calibration improves when agents debate before voting.",
            ])
        }
    }

    /// Button and form field samples.
    private var formControls: some View {
        VStack(alignment: .leading, spacing: 20) {
            ThemedButton(
                title: "Continue",
                systemImage: nil,
                style: .primary,
                isLoading: false,
                isEnabled: true
            ) {}
            ThemedTextField(title: "Title", text: $fieldText, placeholder: "Paper title")
            ThemedConsentField(title: "I confirm this is a synthetic preview.", isOn: $consent)
        }
    }

    /// Attachment and toast samples.
    private var feedback: some View {
        VStack(alignment: .leading, spacing: 20) {
            AttachmentRow(name: "paper.pdf", detail: "PDF · 240 KB", onRemove: {})
            ToastView(message: "Reminder saved on this device", style: .info)
        }
    }
}

#Preview("Margin") {
    ThemePreviewView(theme: .margin)
}

#Preview("Nocturne") {
    ThemePreviewView(theme: .nocturne)
}

#Preview("Tempo") {
    ThemePreviewView(theme: .tempo)
}
