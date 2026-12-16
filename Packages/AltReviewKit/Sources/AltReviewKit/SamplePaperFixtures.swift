import Foundation

/// Seed values for one synthetic paper.
struct SamplePaperSeed: Sendable {
    /// The stable paper identifier.
    let id: String
    /// The paper title.
    let title: String
    /// The synthetic author names.
    let authors: [String]
    /// The venue display name.
    let venueName: String
    /// The venue identifier.
    let venueID: String
    /// The editorial topic.
    let topic: String
    /// The editorial gist.
    let gist: String
    /// The three abstract paragraphs.
    let paragraphs: [String]
    /// The three key points.
    let keyPoints: [String]
    /// The keywords.
    let keywords: [String]
    /// The reading time in minutes.
    let readingMinutes: Int
    /// The cover index.
    let coverIndex: Int
    /// The submission number.
    let number: Int
    /// The publication date.
    let published: Date
}

/// Synthetic papers used in sample mode.
enum SamplePaperFixtures {
    /// The six design-study papers.
    static let papers: [Paper] = seeds.map(makePaper)

    /// Builds one public paper from a seed.
    private static func makePaper(_ seed: SamplePaperSeed) -> Paper {
        let paragraphs = seed.paragraphs
        let editorial = PaperEditorial(
            topic: seed.topic,
            gist: seed.gist,
            abstractParagraphs: paragraphs,
            keyPoints: seed.keyPoints,
            readingMinutes: seed.readingMinutes,
            coverIndex: seed.coverIndex
        )
        return Paper(
            id: seed.id,
            forumID: seed.id,
            title: seed.title,
            authors: seed.authors,
            abstract: paragraphs.joined(separator: "\n\n"),
            venue: seed.venueName,
            venueID: seed.venueID,
            keywords: seed.keywords,
            primaryArea: seed.topic,
            submissionNumber: seed.number,
            publishedDate: seed.published,
            pdfAvailable: true,
            readers: ["everyone"],
            nonreaders: [],
            editorial: editorial
        )
    }

    /// The deterministic paper seeds.
    private static let seeds: [SamplePaperSeed] = [
        SamplePaperSeed(
            id: "small-models-long-contexts",
            title: "Small Models, Long Contexts",
            authors: ["Avery Lumen", "Mira Sol"],
            venueName: "MERIDIAN 2026",
            venueID: "meridian-2026",
            topic: "Efficiency",
            gist: "A compact routing study shows that careful context selection can let small models work across long documents without brute-force attention.",
            paragraphs: [
                "This synthetic study examines how a small language model can read long documents by selecting compact evidence blocks before generation.",
                "Across fictional benchmarks, a lightweight selector keeps the most relevant passages and discards repetitive context, reducing wasted computation.",
                "The authors report that the approach stays stable on synthetic long-context tasks and leaves room for careful human review.",
            ],
            keyPoints: [
                "Selective context beats dumping every paragraph into the prompt.",
                "Small models remain useful when retrieval and routing are deliberate.",
                "The synthetic results favor transparent, inspectable pipelines.",
            ],
            keywords: ["small models", "long context", "efficiency", "routing"],
            readingMinutes: 6,
            coverIndex: 0,
            number: 1,
            published: SampleDates.utc(2026, 1, 15)
        ),
        SamplePaperSeed(
            id: "calibrating-uncertainty-multi-agent-debate",
            title: "Calibrating Uncertainty in Multi-Agent Debate",
            authors: ["Jules Orchard", "Sable Quill"],
            venueName: "Cognition & Systems 2026",
            venueID: "cognition-systems-2026",
            topic: "Agents",
            gist: "A synthetic debate protocol uses calibrated confidence notes to stop agents from amplifying one another's mistakes.",
            paragraphs: [
                "This synthetic paper studies a multi-agent debate setting in which each participant states a claim, a confidence estimate, and the evidence behind it.",
                "The proposed protocol pauses debate when confidence is poorly calibrated and asks agents to re-check the shared record before continuing.",
                "On fictional reasoning tasks, the protocol produces shorter transcripts and fewer confident errors than an unconstrained debate loop.",
            ],
            keyPoints: [
                "Calibrated confidence can act as a brake on agent debate.",
                "Shared records reduce repeated or contradictory claims.",
                "Stopping rules matter as much as the debate format.",
            ],
            keywords: ["agents", "debate", "calibration", "uncertainty"],
            readingMinutes: 8,
            coverIndex: 1,
            number: 2,
            published: SampleDates.utc(2026, 1, 22)
        ),
        SamplePaperSeed(
            id: "what-makes-a-retrieval-good",
            title: "What Makes a Retrieval Good?",
            authors: ["Noor Vela", "Theo Marlow"],
            venueName: "Systems 2026",
            venueID: "systems-2026",
            topic: "Retrieval",
            gist: "A synthetic field note argues that a good retrieval result is timely, traceable, and honest about what it left out.",
            paragraphs: [
                "This synthetic paper asks what practitioners mean when they call a retrieval result good.",
                "The authors separate relevance from usefulness by looking at provenance, freshness, and whether a result exposes its missing evidence.",
                "Their fictional evaluation shows that simple traceability signals help readers judge retrieval quality without reading every source.",
            ],
            keyPoints: [
                "Retrieval quality includes provenance and freshness, not only similarity.",
                "Showing missing evidence makes results easier to trust.",
                "Simple traceability cues can support human judgment.",
            ],
            keywords: ["retrieval", "provenance", "evaluation", "systems"],
            readingMinutes: 5,
            coverIndex: 2,
            number: 3,
            published: SampleDates.utc(2026, 2, 3)
        ),
        SamplePaperSeed(
            id: "quiet-cost-always-on-assistants",
            title: "The Quiet Cost of Always-On Assistants",
            authors: ["Iris Fable", "Cato Wren"],
            venueName: "Human Factors 2026",
            venueID: "human-factors-2026",
            topic: "HCI",
            gist: "A synthetic diary study explores how constant assistance adds small interruptions that accumulate into fatigue.",
            paragraphs: [
                "This synthetic paper follows fictional participants who keep an always-on assistant active throughout a workday.",
                "The diary entries describe a quiet cost: small prompts and suggestions interrupt attention even when each one seems helpful.",
                "The authors propose quiet hours and explicit pause controls as design directions for respectful assistance.",
            ],
            keyPoints: [
                "Frequent small interruptions can add up to noticeable fatigue.",
                "Pause controls make assistance easier to live with.",
                "Design should protect attention as a limited resource.",
            ],
            keywords: ["HCI", "assistants", "attention", "interruption"],
            readingMinutes: 7,
            coverIndex: 3,
            number: 4,
            published: SampleDates.utc(2026, 2, 12)
        ),
        SamplePaperSeed(
            id: "sparse-memory-long-horizon-agents",
            title: "Sparse Memory for Long-Horizon Agents",
            authors: ["Dune Vale", "Ember Sloane"],
            venueName: "MERIDIAN 2026",
            venueID: "meridian-2026",
            topic: "Agents",
            gist: "A synthetic architecture keeps a sparse, reviewable memory so long-running agents can recall decisions without hoarding every token.",
            paragraphs: [
                "This synthetic paper presents a sparse memory design for agents that work across many sessions.",
                "Instead of storing every observation, the agent keeps short decision notes linked to the evidence that justified them.",
                "In fictional tasks, the sparse memory supports consistent follow-through while keeping the stored state small enough to inspect.",
            ],
            keyPoints: [
                "Sparse decision notes can preserve continuity across sessions.",
                "Reviewable memory is easier to correct than an opaque transcript.",
                "Small stored state keeps long-running agents inspectable.",
            ],
            keywords: ["agents", "memory", "long-horizon", "efficiency"],
            readingMinutes: 9,
            coverIndex: 4,
            number: 5,
            published: SampleDates.utc(2026, 2, 20)
        ),
        SamplePaperSeed(
            id: "interfaces-that-wait",
            title: "Interfaces That Wait: Designing for Reflection",
            authors: ["Lark Miro", "Vesper Hale"],
            venueName: "Cognition & Systems 2026",
            venueID: "cognition-systems-2026",
            topic: "HCI",
            gist: "A synthetic design study suggests that interfaces can create calm pauses instead of rushing every decision.",
            paragraphs: [
                "This synthetic paper explores interface patterns that deliberately leave room before a person acts.",
                "The fictional prototypes use short waits, clear summaries, and reversible choices to support reflection.",
                "Participants in the synthetic study reported feeling more deliberate without losing a sense of progress.",
            ],
            keyPoints: [
                "Waiting can be a feature when it supports reflection.",
                "Reversible choices reduce the pressure to decide immediately.",
                "Calm interfaces still need clear feedback and progress.",
            ],
            keywords: ["HCI", "reflection", "interfaces", "calm technology"],
            readingMinutes: 6,
            coverIndex: 0,
            number: 6,
            published: SampleDates.utc(2026, 3, 1)
        ),
    ]
}
