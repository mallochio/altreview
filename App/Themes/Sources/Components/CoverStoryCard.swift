import AltReviewKit
import SwiftUI

/// Featured paper card adapted to Margin, Nocturne, and Tempo.
public struct CoverStoryCard: View {
    /// Paper displayed by the card.
    public let paper: Paper
    /// Whether the paper is saved locally.
    public let isSaved: Bool
    /// Action to open the paper.
    public let onOpen: () -> Void
    /// Action to toggle the saved state.
    public let onToggleSaved: () -> Void
    /// Active theme from the environment.
    @Environment(\.theme) var theme

    /// The themed cover story card.
    public var body: some View {
        switch theme {
        case .margin:
            MarginCoverStoryCard(paper: paper, isSaved: isSaved, onOpen: onOpen, onToggleSaved: onToggleSaved)
        case .nocturne:
            NocturneCoverStoryCard(paper: paper, isSaved: isSaved, onOpen: onOpen, onToggleSaved: onToggleSaved)
        case .tempo:
            TempoCoverStoryCard(paper: paper, isSaved: isSaved, onOpen: onOpen, onToggleSaved: onToggleSaved)
        }
    }
}
