@testable import AltReviewKit
import Foundation
import Testing

@Suite("Access policy and note redaction")
struct AccessPolicyTests {
    @Test("Public readers allow an authenticated viewer and reject anonymous")
    func publicReaders() {
        let viewer = ViewerIdentity(profileID: "~Viewer1")
        #expect(AccessPolicy.canRead(readers: ["everyone"], nonreaders: [], viewer: viewer))
        #expect(AccessPolicy.canRead(readers: ["all"], nonreaders: [], viewer: viewer))
        #expect(!AccessPolicy.canRead(readers: ["everyone"], nonreaders: [], viewer: .init(profileID: "")))
    }

    @Test("Nonreaders override readers and group membership matches exactly")
    func restrictedReaders() {
        let viewer = ViewerIdentity(
            profileID: "~Viewer1",
            emails: ["Viewer@Example.com"],
            groups: ["Venue/Reviewers"]
        )
        #expect(AccessPolicy.canRead(
            readers: ["Venue/Reviewers"],
            nonreaders: [],
            viewer: viewer
        ))
        #expect(!AccessPolicy.canRead(
            readers: ["Venue/Reviewers"],
            nonreaders: ["Venue/Reviewers"],
            viewer: viewer
        ))
        #expect(!AccessPolicy.canRead(
            readers: ["Venue/Authors"],
            nonreaders: [],
            viewer: viewer
        ))
        #expect(!AccessPolicy.canRead(
            readers: ["everyone"],
            nonreaders: ["viewer@example.com"],
            viewer: viewer
        ))
    }

    @Test("Field-level readers only narrow access")
    func fieldRedaction() {
        let viewer = ViewerIdentity(profileID: "~Viewer1", groups: ["Venue/Area_Chairs", "Venue/Reviewers"])
        let content = NoteContent(fields: [
            "title": ContentField(value: .string("Public title"), readers: nil),
            "authors": ContentField(
                value: .array([.string("A. Author")]),
                readers: ["Venue/Reviewers"]
            ),
            "secret": ContentField(
                value: .string("Hidden"),
                readers: ["Venue/Chairs"]
            ),
        ])
        let redacted = content.redacted(for: viewer)
        #expect(redacted.title == "Public title")
        #expect(redacted.authors == ["A. Author"])
        #expect(redacted.value("secret") == nil)
        #expect(redacted.value("title") != nil)
    }

    @Test("Note redaction excludes unreadable notes")
    func noteRedaction() {
        let note = OpenReviewNote(
            id: "n1",
            forum: "n1",
            replyto: nil,
            invitations: ["Venue/-/Submission"],
            number: 1,
            domain: "Venue",
            content: NoteContent(fields: [
                "title": ContentField(value: .string("Title"), readers: nil),
            ]),
            readers: ["Venue/Authors"],
            nonreaders: [],
            writers: [],
            signatures: [],
            createdAt: nil,
            modifiedAt: nil,
            publishedAt: nil,
            deletedAt: nil,
            replyCount: nil,
            directReplyCount: nil,
            writable: nil,
            license: nil
        )
        #expect(note.redacted(by: ViewerIdentity(profileID: "~Viewer1")) == nil)
        let author = ViewerIdentity(profileID: "~Author1", groups: ["Venue/Authors"])
        #expect(note.redacted(by: author)?.content.title == "Title")
    }
}
