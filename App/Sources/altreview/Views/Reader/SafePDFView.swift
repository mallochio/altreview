import PDFKit
import SwiftUI

/// Validates bounded PDF bytes before display.
enum PDFValidation {
    /// The maximum accepted PDF byte count.
    static let maxBytes = 25 * 1024 * 1024

    /// Returns whether data begins with the PDF signature.
    static func isPDF(_ data: Data) -> Bool {
        Array(data.prefix(5)) == [0x25, 0x50, 0x44, 0x46, 0x2D]
    }
}

/// Renders a validated PDF document with PDFKit without script execution.
struct SafePDFView: UIViewRepresentable {
    /// The validated PDF document.
    let document: PDFDocument

    /// Creates the PDF view.
    func makeUIView(context _: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.document = document
        return view
    }

    /// Updates the PDF view.
    func updateUIView(_: PDFView, context _: Context) {}

    /// Compares documents for view updates.
    static func == (lhs: SafePDFView, rhs: SafePDFView) -> Bool {
        lhs.document === rhs.document
    }
}

/// A sheet that displays a bounded PDF or an explanation when invalid.
struct PDFReaderSheet: View {
    /// The paper title shown in the navigation bar.
    let title: String
    /// The PDF bytes to display.
    let data: Data
    /// The active theme.
    @Environment(\.theme) private var theme
    /// Dismisses the sheet.
    @Environment(\.dismiss) private var dismiss

    /// A validated PDF document when the bytes are safe.
    private var document: PDFDocument? {
        guard data.count <= PDFValidation.maxBytes, PDFValidation.isPDF(data) else {
            return nil
        }
        return PDFDocument(data: data)
    }

    /// Renders the PDF sheet.
    var body: some View {
        NavigationStack {
            Group {
                if let document {
                    SafePDFView(document: document)
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    EmptyStateView(
                        title: "PDF unavailable",
                        message: "The document could not be opened safely."
                    )
                }
            }
            .background(theme.palette.background)
            .navigationTitle(SafeContent.plainText(title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(theme.typography.body.weight(.semibold))
                    .foregroundStyle(theme.palette.accentText)
                    .accessibilityLabel(Text("Close PDF"))
                }
            }
        }
        .theme(theme)
    }
}
