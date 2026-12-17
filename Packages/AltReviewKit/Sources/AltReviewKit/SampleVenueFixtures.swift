import Foundation

/// Synthetic venues and venue-specific submission forms.
enum SampleVenueFixtures {
    /// The reference time for fictional open submission windows in this session.
    private static let startedAt = Date.now

    /// The four fictional venues.
    static let venues: [Venue] = [
        Venue(
            id: "meridian-2026",
            name: "MERIDIAN 2026",
            shortName: "MERIDIAN",
            groupID: "sample.meridian.2026",
            description: "A fictional conference for synthetic efficiency and systems papers.",
            submissionDeadline: startedAt.addingTimeInterval(14 * 86400),
            acceptsSubmissions: true
        ),
        Venue(
            id: "cognition-systems-2026",
            name: "Cognition & Systems 2026",
            shortName: "Cognition & Systems",
            groupID: "sample.cognition-systems.2026",
            description: "A fictional conference for synthetic agents, cognition, and systems work.",
            submissionDeadline: startedAt.addingTimeInterval(30 * 86400),
            acceptsSubmissions: true
        ),
        Venue(
            id: "human-factors-2026",
            name: "Human Factors 2026",
            shortName: "Human Factors",
            groupID: "sample.human-factors.2026",
            description: "A fictional venue for synthetic human-centered research.",
            submissionDeadline: SampleDates.utc(2026, 5, 1, hour: 23, minute: 59),
            acceptsSubmissions: false
        ),
        Venue(
            id: "systems-2026",
            name: "Systems 2026",
            shortName: "Systems",
            groupID: "sample.systems.2026",
            description: "A fictional venue for synthetic retrieval and systems notes.",
            submissionDeadline: SampleDates.utc(2026, 6, 1, hour: 23, minute: 59),
            acceptsSubmissions: false
        ),
    ]

    /// The venue-specific submission forms.
    static let forms: [VenueForm] = [meridianForm, cognitionSystemsForm]

    /// The MERIDIAN 2026 submission form.
    private static let meridianForm = VenueForm(
        id: "meridian-2026-submission",
        venueID: "meridian-2026",
        title: "MERIDIAN 2026 Submission",
        instructions: "Complete every required field. This is synthetic sample data; nothing is sent to OpenReview.",
        fields: [
            VenueFormField(
                id: "title",
                label: "Title",
                helpText: "A concise title for the synthetic paper.",
                kind: .singleLine,
                isRequired: true,
                maxLength: 250
            ),
            VenueFormField(
                id: "abstract",
                label: "Abstract",
                helpText: "Describe the synthetic work in plain text.",
                kind: .longText,
                isRequired: true,
                maxLength: 5000
            ),
            VenueFormField(
                id: "authors",
                label: "Authors",
                helpText: "Use fictional author names only.",
                kind: .authors,
                isRequired: true
            ),
            VenueFormField(
                id: "keywords",
                label: "Keywords",
                kind: .multipleChoice,
                isRequired: true,
                choices: ["efficiency", "long-context", "small-models", "systems", "retrieval"]
            ),
            VenueFormField(
                id: "primaryArea",
                label: "Primary area",
                kind: .singleChoice,
                isRequired: true,
                choices: ["Efficiency", "Agents", "Retrieval", "HCI"]
            ),
            VenueFormField(
                id: "consent",
                label: "Consent",
                helpText: "I confirm this is a synthetic sample submission and nothing will be sent.",
                kind: .consent,
                isRequired: true
            ),
        ],
        attachments: [
            AttachmentRequirement(
                id: "pdf",
                label: "PDF",
                isRequired: true,
                allowedExtensions: ["pdf"],
                maxBytesPerFile: 20 * 1024 * 1024,
                maxFileCount: 1,
                helpText: "Upload one PDF up to 20 MB."
            ),
        ],
        audienceSummary: "Visible to MERIDIAN 2026 program chairs and reviewers according to the synthetic sample policy."
    )

    /// The Cognition & Systems 2026 submission form.
    private static let cognitionSystemsForm = VenueForm(
        id: "cognition-systems-2026-submission",
        venueID: "cognition-systems-2026",
        title: "Cognition & Systems 2026 Submission",
        instructions: "Complete the required fields and attach a PDF. Sample mode never sends or uploads anything.",
        fields: [
            VenueFormField(
                id: "title",
                label: "Title",
                kind: .singleLine,
                isRequired: true,
                maxLength: 250
            ),
            VenueFormField(
                id: "abstract",
                label: "Abstract",
                helpText: "Plain text or safe Markdown is supported in the app display.",
                kind: .longText,
                isRequired: true,
                maxLength: 5000
            ),
            VenueFormField(
                id: "authors",
                label: "Authors",
                helpText: "Use fictional author names only.",
                kind: .authors,
                isRequired: true
            ),
            VenueFormField(
                id: "track",
                label: "Track",
                kind: .singleChoice,
                isRequired: true,
                choices: ["Agents", "Cognition & Systems", "Human Factors"]
            ),
            VenueFormField(
                id: "artifactLink",
                label: "Artifact link",
                helpText: "Optional https link to a synthetic artifact.",
                kind: .singleLine,
                isRequired: false,
                maxLength: 500
            ),
            VenueFormField(
                id: "consent",
                label: "Consent",
                helpText: "I confirm this is a synthetic sample submission and nothing will be sent.",
                kind: .consent,
                isRequired: true
            ),
        ],
        attachments: [
            AttachmentRequirement(
                id: "pdf",
                label: "PDF",
                isRequired: true,
                allowedExtensions: ["pdf"],
                maxBytesPerFile: 10 * 1024 * 1024,
                maxFileCount: 1,
                helpText: "Upload one PDF up to 10 MB."
            ),
            AttachmentRequirement(
                id: "supplementary",
                label: "Supplementary material",
                isRequired: false,
                allowedExtensions: ["pdf", "zip"],
                maxBytesPerFile: 20 * 1024 * 1024,
                maxFileCount: 2,
                helpText: "Optional: up to two PDF or ZIP files, 20 MB each."
            ),
        ],
        audienceSummary: "Visible to Cognition & Systems 2026 program chairs and reviewers according to the synthetic sample policy."
    )
}
