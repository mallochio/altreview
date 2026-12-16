import AltReviewKit
import SwiftUI

/// Renders the loaded feed papers with theme-specific layouts.
struct FeedPapersView: View {
    /// The Read navigation path.
    @Binding var readPath: NavigationPath
    /// The active theme.
    @Environment(\.theme) private var theme
    /// The shared application model.
    @Environment(AppModel.self) private var model

    /// Renders the paper layout and pagination.
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let error = model.feedError {
                ErrorBannerView(message: error)
            }
            if model.savedOnly {
                paperList(model.displayedPapers)
            } else if theme == .tempo {
                tempoShelf
            } else {
                featuredAndList
            }
            if model.nextCursor != nil {
                AppButton(
                    title: "Load more",
                    style: .secondary,
                    isLoading: model.feedIsLoadingMore,
                    isEnabled: !model.feedIsLoadingMore
                ) {
                    Task {
                        await model.loadMoreFeed()
                    }
                }
            }
        }
    }

    /// Renders the featured paper and numbered rows for Margin and Nocturne.
    @ViewBuilder
    private var featuredAndList: some View {
        let papers = model.displayedPapers
        if let first = papers.first {
            AppCoverStoryCard(
                paper: first,
                isSaved: model.isSaved(first),
                onOpen: {
                    readPath.append(ReadRoute.paper(first))
                },
                onToggleSaved: {
                    Task {
                        await model.toggleSaved(first)
                    }
                }
            )
            ForEach(Array(papers.dropFirst().enumerated()), id: \.element.id) { offset, paper in
                PaperRowCard(
                    paper: paper,
                    index: offset + 2,
                    isSaved: model.isSaved(paper),
                    onOpen: {
                        readPath.append(ReadRoute.paper(paper))
                    },
                    onToggleSaved: {
                        Task {
                            await model.toggleSaved(paper)
                        }
                    }
                )
            }
        }
    }

    /// Renders Tempo's hero and two-column shelf.
    @ViewBuilder
    private var tempoShelf: some View {
        let papers = model.displayedPapers
        if let first = papers.first {
            AppCoverStoryCard(
                paper: first,
                isSaved: model.isSaved(first),
                onOpen: {
                    readPath.append(ReadRoute.paper(first))
                },
                onToggleSaved: {
                    Task {
                        await model.toggleSaved(first)
                    }
                }
            )
            let columns = [
                GridItem(.flexible(), spacing: theme.layout.gridSpacing),
                GridItem(.flexible(), spacing: theme.layout.gridSpacing),
            ]
            LazyVGrid(columns: columns, spacing: theme.layout.gridSpacing) {
                ForEach(Array(papers.dropFirst()), id: \.id) { paper in
                    AppPaperShelfTile(
                        paper: paper,
                        isSaved: model.isSaved(paper),
                        onOpen: {
                            readPath.append(ReadRoute.paper(paper))
                        },
                        onToggleSaved: {
                            Task {
                                await model.toggleSaved(paper)
                            }
                        }
                    )
                }
            }
        }
    }

    /// Renders a plain list of rows, used for saved papers.
    private func paperList(_ papers: [Paper]) -> some View {
        VStack(spacing: 12) {
            ForEach(papers, id: \.id) { paper in
                PaperRowCard(
                    paper: paper,
                    index: nil,
                    isSaved: model.isSaved(paper),
                    onOpen: {
                        readPath.append(ReadRoute.paper(paper))
                    },
                    onToggleSaved: {
                        Task {
                            await model.toggleSaved(paper)
                        }
                    }
                )
            }
        }
    }
}
