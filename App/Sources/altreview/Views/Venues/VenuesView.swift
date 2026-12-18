import AltReviewKit
import SwiftUI

/// Lists available venues and connects them to reading and submission.
struct VenuesView: View {
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// Returns to the feed after selection.
    @Environment(\.dismiss) private var dismiss

    /// A venue list with explicit loading and error states.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.layout.sectionSpacing) {
                AppModeBadge(mode: model.mode)
                content
            }
            .padding(theme.layout.contentInset)
        }
        .background(theme.palette.background.ignoresSafeArea())
        .tabBarClearance()
        .navigationTitle("Conferences")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await model.loadVenues() }
    }

    /// Venue cards or a retryable explanation.
    @ViewBuilder
    private var content: some View {
        if model.venuesAreLoading, model.venues.isEmpty {
            LoadingStateView(label: "Loading conferences")
        } else if let error = model.venuesError {
            ErrorStateView(title: "Conferences unavailable", message: error) {
                Task { await model.loadVenues() }
            }
        } else if model.venues.isEmpty {
            Text("No conferences are available.").foregroundStyle(theme.palette.textSecondary)
            AppButton(title: "Reload", style: .secondary) { Task { await model.loadVenues() } }
        } else {
            ForEach(model.venues) { venue in card(venue) }
        }
    }

    /// A venue's name, deadline, and available actions.
    private func card(_ venue: Venue) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(SafeContent.plainText(venue.name)).font(theme.typography.title).accessibilityAddTraits(.isHeader)
            Text(SafeContent.plainText(venue.groupID)).font(theme.typography.caption)
            if let date = venue.submissionDeadline {
                Text("Deadline: \(date.formatted(date: .abbreviated, time: .shortened))")
            }
            AppButton(title: model.selectedVenue?.id == venue.id ? "View selected papers" : "View papers", style: .secondary) {
                Task {
                    if await model.selectVenue(venue.id) { dismiss() }
                }
            }
            if venue.acceptsSubmissions {
                NavigationLink("Submit paper", value: ReadRoute.submission(venue))
                    .frame(minHeight: theme.layout.minTapTarget)
            } else {
                Text("Not accepting submissions").foregroundStyle(theme.palette.textSecondary)
            }
        }
        .font(theme.typography.body)
        .foregroundStyle(theme.palette.textPrimary)
        .padding(theme.layout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.palette.surface, in: RoundedRectangle(cornerRadius: theme.layout.cardCornerRadius))
    }
}
