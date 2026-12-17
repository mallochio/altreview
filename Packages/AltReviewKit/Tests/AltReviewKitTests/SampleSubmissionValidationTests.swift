@testable import AltReviewKit
import Foundation
import Testing

@Suite("Sample submission validation and forms")
struct SampleSubmissionValidationTests {
    @Test("Valid MERIDIAN draft previews fields and attachments and confirms as mock")
    func validMeridianSubmission() async throws {
        let service = SampleAltReviewService()
        let draft = meridianDraft()
        let preview = try await service.prepareSubmission(draft)
        #expect(preview.kind == .submission)
        #expect(preview.isMock)
        #expect(preview.attachments.count == 1)
        #expect(preview.attachments[0].name == "paper.pdf")
        #expect(preview.fields.count == 6)
        #expect(preview.fields.first { $0.label == "Title" }?.value == "Synthetic Paper")
        #expect(preview.audience.displayName.contains("MERIDIAN 2026"))
        #expect(preview.warnings.contains { $0.contains("nothing will be sent") })
        let receipt = try await service.confirmSubmission(preview)
        #expect(receipt.kind == .submission)
        #expect(receipt.isMock)
        #expect(receipt.message.contains("not sent"))
        let replay = try await service.confirmSubmission(preview)
        #expect(replay.id == receipt.id)
    }

    @Test("Required fields, limits, choices, authors, and consent are validated")
    func fieldValidation() async {
        let service = SampleAltReviewService()
        var draft = meridianDraft()
        draft.values["title"] = .text("")
        await expectInvalid(service, draft, message: "Title is required.")
        draft = meridianDraft()
        draft.values["title"] = .text(String(repeating: "a", count: 251))
        await expectInvalid(service, draft, message: "Title must be at most 250 characters.")
        draft = meridianDraft()
        draft.values["primaryArea"] = .text("Unknown")
        await expectInvalid(service, draft, message: "Choose a valid option for Primary area.")
        draft = meridianDraft()
        draft.values["consent"] = .consent(false)
        await expectInvalid(service, draft, message: "Consent is required.")
        draft = meridianDraft()
        draft.values["authors"] = .text("Wrong kind")
        await expectInvalid(service, draft, message: "Authors expects author names.")
        draft = meridianDraft()
        draft.values["unknown"] = .text("Extra")
        await expectInvalid(service, draft, message: "Unknown field: unknown.")
    }

    @Test("Attachment rules validate required files, extensions, and byte caps")
    func attachmentValidation() async {
        let service = SampleAltReviewService()
        var draft = meridianDraft()
        draft.attachments = []
        await expectInvalid(service, draft, message: "PDF is required.")
        draft = meridianDraft()
        draft.attachments = [attachment(name: "paper.txt", type: "text/plain")]
        await expectAltReviewError(
            { _ = try await service.prepareSubmission(draft) },
            equals: .unsupportedContentType("text/plain")
        )
        draft = cognitionDraft()
        let oversized = Data(count: 10 * 1024 * 1024 + 1)
        draft.attachments = [
            DraftAttachment(
                fileName: "paper.pdf",
                contentType: "application/pdf",
                byteCount: oversized.count,
                data: oversized
            ),
        ]
        await expectAltReviewError(
            { _ = try await service.prepareSubmission(draft) },
            equals: .payloadTooLarge(limitBytes: 10 * 1024 * 1024)
        )
    }

    @Test("Cognition & Systems accepts optional link and supplementary files")
    func cognitionSubmission() async throws {
        let service = SampleAltReviewService()
        var draft = cognitionDraft()
        draft.values["artifactLink"] = .text("https://example.test/artifact")
        draft.attachments = [
            attachment(name: "paper.pdf", type: "application/pdf"),
            attachment(name: "supplement.zip", type: "application/zip"),
            attachment(name: "appendix.pdf", type: "application/pdf"),
        ]
        let preview = try await service.prepareSubmission(draft)
        #expect(preview.attachments.count == 3)
        #expect(preview.fields.first { $0.label == "Artifact link" }?.value == "https://example.test/artifact")
        #expect(preview.fields.first { $0.label == "Track" }?.value == "Agents")
        draft.attachments.append(
            attachment(name: "extra.zip", type: "application/zip")
        )
        await expectAltReviewError(
            { _ = try await service.prepareSubmission(draft) },
            equals: .invalidInput("Too many files for extra.zip.")
        )
    }

    @Test("A supplementary PDF cannot satisfy the required manuscript slot")
    func attachmentSlots() async throws {
        let service = SampleAltReviewService()
        var draft = cognitionDraft()
        let supplement = attachment(name: "appendix.pdf", type: "application/pdf", requirementID: "supplementary")
        draft.attachments = [supplement]
        await expectInvalid(service, draft, message: "PDF is required.")

        draft.attachments.append(attachment(name: "paper.pdf", type: "application/pdf", requirementID: "pdf"))
        let preview = try await service.prepareSubmission(draft)
        #expect(preview.attachments.map(\.requirementLabel) == ["Supplementary material", "PDF"])
        #expect(preview.attachments.map(\.name) == ["appendix.pdf", "paper.pdf"])
    }

    @Test("Inconsistent attachment byte count and unknown venues are rejected")
    func attachmentConsistency() async {
        let service = SampleAltReviewService()
        var draft = meridianDraft()
        draft.attachments = [
            DraftAttachment(
                fileName: "paper.pdf",
                contentType: "application/pdf",
                byteCount: 999,
                data: Data("%PDF-1.4".utf8)
            ),
        ]
        await expectInvalid(
            service,
            draft,
            message: "paper.pdf has an inconsistent byte count."
        )
        let unknown = SubmissionDraft(venueID: "missing", values: [:], attachments: [])
        await expectCapabilityUnavailable(
            { _ = try await service.prepareSubmission(unknown) },
            feature: .submissionForm,
            state: .unsupported(reason: "This venue does not accept sample submissions.")
        )
    }

    private func expectInvalid(
        _ service: SampleAltReviewService,
        _ draft: SubmissionDraft,
        message: String
    ) async {
        await expectAltReviewError(
            { _ = try await service.prepareSubmission(draft) },
            equals: .invalidInput(message)
        )
    }

    private func attachment(name: String, type: String, requirementID: String? = nil) -> DraftAttachment {
        let data = Data("%PDF-1.4 synthetic".utf8)
        return DraftAttachment(
            fileName: name,
            contentType: type,
            byteCount: data.count,
            data: data,
            requirementID: requirementID
        )
    }

    private func meridianDraft() -> SubmissionDraft {
        SubmissionDraft(
            venueID: "meridian-2026",
            values: [
                "title": .text("Synthetic Paper"),
                "abstract": .text("A synthetic abstract."),
                "authors": .authors(["Avery Lumen"]),
                "keywords": .choices(["efficiency"]),
                "primaryArea": .text("Efficiency"),
                "consent": .consent(true),
            ],
            attachments: [attachment(name: "paper.pdf", type: "application/pdf")]
        )
    }

    private func cognitionDraft() -> SubmissionDraft {
        SubmissionDraft(
            venueID: "cognition-systems-2026",
            values: [
                "title": .text("Synthetic Cognition Paper"),
                "abstract": .text("A synthetic abstract."),
                "authors": .authors(["Jules Orchard"]),
                "track": .text("Agents"),
                "consent": .consent(true),
            ],
            attachments: [attachment(name: "paper.pdf", type: "application/pdf")]
        )
    }
}
