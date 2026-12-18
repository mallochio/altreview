import AltReviewKit
import SwiftUI

/// The front feed with search, topic chips, venue filters, and saved papers.
struct FeedView: View {
    /// Controls the settings sheet.
    @Binding var showSettings: Bool
    /// The Read navigation path.
    @Binding var readPath: NavigationPath
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model
    /// Whether Reduce Motion is enabled.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Whether any filter is active.
    private var hasActiveFilter: Bool {
        !model.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || model.selectedTopic != "All"
            || model.selectedVenueID != nil
            || model.savedOnly
    }

    /// The large title for the active theme.
    private var screenTitle: String {
        switch theme {
        case .margin: "Today's reading"
        case .nocturne: "Tonight's stack."
        case .tempo: "Pick up where you left off."
        }
    }

    /// The subtitle line for the active theme.
    private var screenSubtitle: String {
        let count = model.displayedPapers.count
        let papersLabel = count == 1 ? "1 paper" : "\(count) papers"
        if let venue = model.selectedVenue {
            return "\(SafeContent.plainText(venue.name)) · \(papersLabel)"
        }
        return model.mode == .sample ? "\(papersLabel) in the sample edition" : papersLabel
    }

    /// The feed content.
    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(alignment: .leading, spacing: theme.layout.sectionSpacing) {
                header
                AppModeBadge(mode: model.mode)
                titleBlock
                AppSearchField(
                    text: $model.searchText,
                    placeholder: "Search papers, authors, venues"
                )
                filterRow
                if hasActiveFilter {
                    activeFilterRow
                }
                feedContent
            }
            .padding(.horizontal, theme.layout.contentInset)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(theme.palette.background.ignoresSafeArea())
        .tabBarScrollEdge()
        .tabBarClearance()
        .toolbar(.hidden, for: .navigationBar)
        .refreshable {
            await model.reloadFeed()
        }
        .task(id: model.searchText) {
            guard model.feedHasLoaded else {
                return
            }
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else {
                return
            }
            await model.applySearch()
        }
    }

    /// The brand header with conference and settings actions.
    private var header: some View {
        HStack(spacing: 8) {
            BrandWordmarkView(markSize: 30)
            Spacer()
            NavigationLink(value: ReadRoute.venues) {
                Image(systemName: "building.columns")
                    .font(theme.typography.body.weight(.semibold))
                    .foregroundStyle(theme.palette.textPrimary)
                    .frame(width: theme.layout.minTapTarget, height: theme.layout.minTapTarget)
                    .background(
                        theme.palette.surface,
                        in: RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: theme.layout.controlCornerRadius, style: .continuous)
                            .stroke(theme.palette.line, lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Conferences and venues"))
            AppIconButton(
                systemImage: "gearshape",
                accessibilityLabel: "Settings"
            ) {
                showSettings = true
            }
        }
    }

    /// The themed title and count subtitle.
    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(screenTitle)
                .font(theme.typography.display)
                .foregroundStyle(theme.palette.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(screenSubtitle)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.palette.textSecondary)
                .contentTransition(theme.motion.numericTransition(reduceMotion: reduceMotion))
        }
    }

    /// The horizontally scrolling topic, saved, and venue chips.
    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(model.topics, id: \.self) { topic in
                    AppTopicChip(
                        title: topic,
                        isSelected: model.selectedTopic == topic
                    ) {
                        Task {
                            await model.selectTopic(topic)
                        }
                    }
                }
                AppTopicChip(title: "Saved", isSelected: model.savedOnly) {
                    Task {
                        await model.setSavedOnly(!model.savedOnly)
                    }
                }
                venueChip
            }
            .padding(.vertical, 2)
        }
    }

    /// A chip linking to conference selection.
    private var venueChip: some View {
        NavigationLink(value: ReadRoute.venues) {
            Label(
                model.selectedVenue.map { SafeContent.plainText($0.name) } ?? "Conferences",
                systemImage: "building.columns"
            )
            .font(theme.typography.chip)
            .foregroundStyle(theme.palette.chipForeground)
            .padding(.horizontal, 14)
            .frame(minHeight: theme.layout.minTapTarget)
            .background(
                theme.palette.chipBackground,
                in: RoundedRectangle(cornerRadius: theme.layout.chipCornerRadius, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Conferences"))
    }

    /// Active filter pills with a single clear action.
    private var activeFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let venue = model.selectedVenue {
                    filterPill(title: SafeContent.plainText(venue.name)) {
                        Task {
                            await model.selectVenue(nil)
                        }
                    }
                }
                if model.selectedTopic != "All" {
                    filterPill(title: model.selectedTopic) {
                        Task {
                            await model.selectTopic("All")
                        }
                    }
                }
                if model.savedOnly {
                    filterPill(title: "Saved only") {
                        Task {
                            await model.setSavedOnly(false)
                        }
                    }
                }
                Button("Clear filters") {
                    Task {
                        await model.clearFilters()
                    }
                }
                .font(theme.typography.footnote.weight(.semibold))
                .foregroundStyle(theme.palette.accentText)
                .frame(minHeight: theme.layout.minTapTarget)
                .accessibilityLabel(Text("Clear all filters"))
            }
        }
    }

    /// A removable active filter pill.
    private func filterPill(title: String, onClear: @escaping () -> Void) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(theme.typography.caption)
                .foregroundStyle(theme.palette.textPrimary)
                .lineLimit(1)
            Button(action: onClear) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(theme.palette.textSecondary)
                    .frame(width: theme.layout.minTapTarget, height: theme.layout.minTapTarget)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(Text("Remove \(title) filter"))
        }
        .padding(.leading, 10)
        .frame(minHeight: theme.layout.minTapTarget)
        .background(
            theme.palette.surface,
            in: RoundedRectangle(cornerRadius: theme.layout.chipCornerRadius, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: theme.layout.chipCornerRadius, style: .continuous)
                .stroke(theme.palette.line, lineWidth: 1)
        }
    }

    /// Renders loading, error, empty, or paper content.
    @ViewBuilder
    private var feedContent: some View {
        if model.feedIsLoading && !model.feedHasLoaded {
            LoadingStateView(label: "Loading papers")
        } else if let error = model.feedError, model.papers.isEmpty {
            ErrorStateView(
                title: "Couldn't load papers",
                message: error
            ) {
                Task {
                    await model.reloadFeed()
                }
            }
        } else if model.displayedPapers.isEmpty {
            emptyContent
        } else {
            FeedPapersView(readPath: $readPath)
        }
    }

    /// Renders the appropriate empty or no-results state.
    @ViewBuilder
    private var emptyContent: some View {
        if model.savedOnly, model.hasBookmarks {
            EmptyStateView(title: "No saved papers match", message: "Try a different search or clear the filters.", actionTitle: "Clear filters") {
                Task { await model.clearFilters(keepSaved: true) }
            }
        } else if model.savedOnly {
            EmptyStateView(title: "No saved papers yet", message: "Tap the bookmark on any paper to keep it on this device.", actionTitle: "Browse papers") {
                Task { await model.setSavedOnly(false) }
            }
        } else if hasActiveFilter {
            EmptyStateView(title: "No papers match", message: "Try a different search or clear the filters.", actionTitle: "Clear filters") {
                Task { await model.clearFilters() }
            }
        } else {
            EmptyStateView(title: "Nothing here yet", message: "This feed has no papers to show right now.", actionTitle: "Refresh") {
                Task { await model.reloadFeed() }
            }
        }
    }
}
