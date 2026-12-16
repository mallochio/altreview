import AltReviewKit
import Foundation

/// The two primary tabs in altreview.
enum AppTab: Hashable {
    /// Browse and read papers.
    case read
    /// Review pending and completed tasks.
    case tasks
}

/// Routes pushed on the Read navigation stack.
enum ReadRoute: Hashable {
    /// A paper's reading screen.
    case paper(Paper)
    /// A paper's threaded discussion.
    case discussion(Paper)
    /// The venue and conference list.
    case venues
    /// A venue's submission form.
    case submission(Venue)
}

/// Routes pushed on the Tasks navigation stack.
enum TasksRoute: Hashable {
    /// A paper opened from a task, identified by its identifier.
    case paper(String)
}

/// Visual tone for a transient toast message.
enum AppToastStyle: Equatable, Sendable {
    /// Neutral informational tone.
    case info
    /// Successful action tone.
    case success
    /// Error tone.
    case error
}

/// A transient message shown above the app content.
struct ToastMessage: Identifiable, Equatable, Sendable {
    /// Unique identity for animation and dismissal.
    let id: UUID
    /// The text shown to the reader.
    let text: String
    /// The visual tone of the toast.
    let style: AppToastStyle

    /// Creates a toast with a fresh identity.
    init(text: String, style: AppToastStyle) {
        id = UUID()
        self.text = text
        self.style = style
    }
}
