import AltReviewKit
import SwiftUI

/// Loads a paper by identifier and presents the reader.
struct PaperLoaderView: View {
    /// The paper identifier to load.
    let paperID: String
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// The loaded paper.
    @State private var paper: Paper?
    /// A loading error message.
    @State private var errorMessage: String?
    /// Whether the paper is loading.
    @State private var isLoading = true

    /// Renders the loaded paper or loading and error states.
    var body: some View {
        Group {
            if let paper {
                PaperReaderView(paper: paper)
            } else if isLoading {
                LoadingStateView(label: "Loading paper")
            } else {
                ErrorStateView(
                    title: "Couldn't open paper",
                    message: errorMessage ?? "This paper could not be loaded."
                ) {
                    Task {
                        await load()
                    }
                }
            }
        }
        .background(theme.palette.background)
        .task {
            if paper == nil {
                await load()
            }
        }
    }

    /// Loads the paper from the active service.
    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            paper = try await model.loadPaper(id: paperID)
        } catch {
            errorMessage = model.message(for: error)
        }
        isLoading = false
    }
}
