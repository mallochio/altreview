import Foundation

/// Validates submission attachments against venue requirements.
enum AttachmentValidator {
    /// Validates attachments and returns preview attachment summaries.
    static func validate(
        attachments: [DraftAttachment],
        requirements: [AttachmentRequirement]
    ) throws -> [PreviewAttachment] {
        guard !attachments.isEmpty else {
            if let required = requirements.first(where: { $0.isRequired }) {
                throw AltReviewError.invalidInput("\(required.label) is required.")
            }
            return []
        }
        let indices = try assign(attachments: attachments, requirements: requirements)
        for (attachment, index) in zip(attachments, indices) {
            try validate(attachment: attachment, requirement: requirements[index])
        }
        try validateRequired(requirements: requirements, indices: indices)
        return attachments.map {
            PreviewAttachment(
                name: $0.fileName,
                byteCount: $0.data.count,
                contentType: $0.contentType
            )
        }
    }

    /// Returns attachment-to-requirement assignments for live uploads.
    static func assignments(
        attachments: [DraftAttachment],
        requirements: [AttachmentRequirement]
    ) throws -> [(requirement: AttachmentRequirement, attachment: DraftAttachment)] {
        let indices = try assign(
            attachments: attachments,
            requirements: requirements
        )
        return zip(attachments, indices).map { attachment, index in
            (requirements[index], attachment)
        }
    }

    /// Assigns each attachment to a requirement with capacity.
    private static func assign(
        attachments: [DraftAttachment],
        requirements: [AttachmentRequirement]
    ) throws -> [Int] {
        var used = Array(repeating: 0, count: requirements.count)
        var indices: [Int] = []
        for attachment in attachments {
            let ext = fileExtension(attachment.fileName)
            let candidate = candidateIndex(
                for: ext,
                requirements: requirements,
                used: used
            )
            guard candidate.matched else {
                let type = attachment.contentType.isEmpty ? attachment.fileName : attachment.contentType
                throw AltReviewError.unsupportedContentType(type)
            }
            guard let index = candidate.index else {
                throw AltReviewError.invalidInput("Too many files for \(attachment.fileName).")
            }
            used[index] += 1
            indices.append(index)
        }
        return indices
    }

    /// Finds the first matching requirement with remaining capacity.
    private static func candidateIndex(
        for ext: String,
        requirements: [AttachmentRequirement],
        used: [Int]
    ) -> (matched: Bool, index: Int?) {
        var matched = false
        for (index, requirement) in requirements.enumerated() {
            let allowed = requirement.allowedExtensions.contains {
                $0.lowercased() == ext
            }
            guard allowed else { continue }
            matched = true
            if used[index] < requirement.maxFileCount {
                return (true, index)
            }
        }
        return (matched, nil)
    }

    /// Validates one attachment's size and consistency.
    private static func validate(
        attachment: DraftAttachment,
        requirement: AttachmentRequirement
    ) throws {
        guard attachment.byteCount == attachment.data.count else {
            throw AltReviewError.invalidInput("\(attachment.fileName) has an inconsistent byte count.")
        }
        guard attachment.data.count <= requirement.maxBytesPerFile else {
            throw AltReviewError.payloadTooLarge(limitBytes: requirement.maxBytesPerFile)
        }
    }

    /// Ensures every required requirement has at least one attachment.
    private static func validateRequired(
        requirements: [AttachmentRequirement],
        indices: [Int]
    ) throws {
        let used = Set(indices)
        for (index, requirement) in requirements.enumerated() where requirement.isRequired {
            guard used.contains(index) else {
                throw AltReviewError.invalidInput("\(requirement.label) is required.")
            }
        }
    }

    /// Returns the lowercased file extension.
    private static func fileExtension(_ fileName: String) -> String {
        fileName.split(separator: ".").last.map { $0.lowercased() } ?? ""
    }
}
