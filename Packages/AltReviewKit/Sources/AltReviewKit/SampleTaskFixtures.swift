import Foundation

/// Synthetic tasks used in sample mode.
enum SampleTaskFixtures {
    /// The six sample tasks t1 through t6.
    static let tasks: [TaskItem] = [
        TaskItem(
            id: "t1",
            title: "Skim & annotate",
            paperID: "small-models-long-contexts",
            paperTitle: "Small Models, Long Contexts",
            dueDate: SampleDates.utc(2026, 12, 20, hour: 9),
            kind: .read,
            source: .sample,
            isCompleted: false
        ),
        TaskItem(
            id: "t2",
            title: "Write your take",
            paperID: "calibrating-uncertainty-multi-agent-debate",
            paperTitle: "Calibrating Uncertainty in Multi-Agent Debate",
            dueDate: SampleDates.utc(2026, 12, 22, hour: 9),
            kind: .write,
            source: .sample,
            isCompleted: false
        ),
        TaskItem(
            id: "t3",
            title: "Decide: cite or skip",
            paperID: "what-makes-a-retrieval-good",
            paperTitle: "What Makes a Retrieval Good?",
            dueDate: SampleDates.utc(2026, 12, 24, hour: 9),
            kind: .decide,
            source: .sample,
            isCompleted: false
        ),
        TaskItem(
            id: "t4",
            title: "Review methods",
            paperID: "quiet-cost-always-on-assistants",
            paperTitle: "The Quiet Cost of Always-On Assistants",
            dueDate: SampleDates.utc(2026, 12, 1, hour: 9),
            kind: .review,
            source: .sample,
            isCompleted: true
        ),
        TaskItem(
            id: "t5",
            title: "Annotate key claim",
            paperID: "sparse-memory-long-horizon-agents",
            paperTitle: "Sparse Memory for Long-Horizon Agents",
            dueDate: SampleDates.utc(2026, 12, 5, hour: 9),
            kind: .annotate,
            source: .sample,
            isCompleted: true
        ),
        TaskItem(
            id: "t6",
            title: "Complete reading",
            paperID: "interfaces-that-wait",
            paperTitle: "Interfaces That Wait: Designing for Reflection",
            dueDate: SampleDates.utc(2026, 12, 8, hour: 9),
            kind: .read,
            source: .sample,
            isCompleted: true
        ),
    ]
}
