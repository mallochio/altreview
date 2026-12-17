import SwiftUI

/// Presents a generated calendar file for sharing.
struct ICSExportSheet: View {
    /// Identifies an export by its file URL.
    struct Export: Identifiable {
        /// The generated file.
        let url: URL
        /// The sheet presentation identity.
        var id: URL { url }
    }

    /// The file to share.
    let url: URL
    /// The active theme.
    @Environment(\.theme) private var theme
    /// Closes the sheet.
    @Environment(\.dismiss) private var dismiss

    /// The privacy notice and share action.
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeaderView(title: "Export .ics") { dismiss() }
            Text("This file contains a one-hour event with a 15-minute alarm and no paper, task, venue, or account details.")
                .font(theme.typography.body)
                .foregroundStyle(theme.palette.textSecondary)
            ShareLink(item: url) {
                Label("Share calendar file", systemImage: "square.and.arrow.up")
                    .frame(minHeight: theme.layout.minTapTarget)
            }
            Spacer()
        }
        .padding(theme.layout.contentInset)
        .background(theme.palette.sheetBackground.ignoresSafeArea())
        .presentationDetents([.medium, .large])
    }
}
