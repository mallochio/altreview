import Foundation

/// A pending or completed reading task.
public struct TaskItem: Identifiable, Hashable, Codable, Sendable {
    /// The task identifier.
    public let id: String
    /// The task title.
    public let title: String
    /// The optional linked paper identifier.
    public let paperID: String?
    /// The optional linked paper title.
    public let paperTitle: String?
    /// The optional due date.
    public let dueDate: Date?
    /// The task kind.
    public let kind: TaskKind
    /// The task source.
    public let source: TaskSource
    /// Whether the task is completed.
    public var isCompleted: Bool

    /// Creates a task item.
    // swiftlint:disable:next function_parameter_count - reason: canonical public memberwise initializer required by the app contract
    public init(
        id: String,
        title: String,
        paperID: String? = nil,
        paperTitle: String? = nil,
        dueDate: Date? = nil,
        kind: TaskKind,
        source: TaskSource,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.paperID = paperID
        self.paperTitle = paperTitle
        self.dueDate = dueDate
        self.kind = kind
        self.source = source
        self.isCompleted = isCompleted
    }
}

/// The kind of a reading task.
public enum TaskKind: String, Codable, Sendable, Hashable {
    /// A reading task.
    case read
    /// An annotation task.
    case annotate
    /// A writing task.
    case write
    /// A decision task.
    case decide
    /// A review task.
    case review
}

/// The source of a task.
public enum TaskSource: String, Codable, Sendable, Hashable {
    /// A synthetic sample task.
    case sample
    /// A local user-created task.
    case local
    /// A live assignment task.
    case liveAssignment
}
