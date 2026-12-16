import AltReviewKit
import SwiftUI
import UniformTypeIdentifiers

/// Picks bounded files for one venue attachment requirement.
struct SubmissionAttachments: View {
    /// The venue's file rules.
    let requirement: AttachmentRequirement
    /// The selected local files.
    @Binding var files: [DraftAttachment]
    /// Opens the document picker.
    @State private var picking = false
    /// The latest local validation message.
    @State private var error: String?

    /// The rules, file list and add action.
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AppFieldHeader(label: SafeContent.plainText(requirement.label), isRequired: requirement.isRequired, helpText: limits)
            ForEach(files) { file in
                AttachmentRowView(name: SafeContent.plainText(file.fileName), detail: detail(file)) {
                    files.removeAll { $0.id == file.id }
                    error = nil
                }
            }
            if let error { AppFieldError(message: error) }
            AppButton(title: "Add file", systemImage: "paperclip", style: .secondary, isEnabled: files.count < requirement.maxFileCount) {
                picking = true
            }
        }
        .fileImporter(isPresented: $picking, allowedContentTypes: [.item], onCompletion: add)
    }

    /// The file count, types and per-file limit.
    private var limits: String {
        let types = requirement.allowedExtensions.joined(separator: ", ")
        return "\(types) · Up to \(requirement.maxFileCount) · \(size(requirement.maxBytesPerFile)) per file"
    }

    /// Formats the attachment's type and size.
    private func detail(_ file: DraftAttachment) -> String {
        "\(file.contentType) · \(size(file.byteCount))"
    }

    /// Formats a file size using the system's file units.
    private func size(_ bytes: Int) -> String {
        ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
    }

    /// Loads the selected file or announces a useful local error.
    private func add(_ result: Result<URL, Error>) {
        do {
            guard files.count < requirement.maxFileCount else {
                throw AltReviewError.invalidInput("Remove a file before adding another.")
            }
            try files.append(readFile(result.get()))
            error = nil
        } catch {
            let message = (error as? AltReviewError)?.errorDescription ?? "Couldn't read this file. Choose another file."
            self.error = message
            AccessibilityNotification.Announcement(message).post()
        }
    }

    /// Reads at most one byte past the venue limit from a regular file.
    private func readFile(_ url: URL) throws -> DraftAttachment {
        let ext = url.pathExtension.lowercased()
        guard requirement.allowedExtensions.contains(where: { $0.lowercased() == ext }) else {
            throw AltReviewError.invalidInput("Choose one of: \(requirement.allowedExtensions.joined(separator: ", ")).")
        }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let metadata = try url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        guard metadata.isRegularFile == true else { throw AltReviewError.invalidInput("Choose a regular file.") }
        let limit = min(requirement.maxBytesPerFile, 20 * 1024 * 1024)
        guard limit > 0, let byteCount = metadata.fileSize, byteCount <= limit else {
            throw AltReviewError.payloadTooLarge(limitBytes: limit)
        }
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        let data = try handle.read(upToCount: limit + 1) ?? Data()
        guard data.count <= limit else { throw AltReviewError.payloadTooLarge(limitBytes: limit) }
        let type = UTType(filenameExtension: ext)?.preferredMIMEType ?? "application/octet-stream"
        return DraftAttachment(
            fileName: url.lastPathComponent,
            contentType: type,
            byteCount: data.count,
            data: data,
            requirementID: requirement.id
        )
    }
}
