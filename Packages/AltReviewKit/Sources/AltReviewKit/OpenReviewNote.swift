import Foundation
import OpenReviewAPI

/// A content field with its value and optional field-level readers.
struct ContentField: Hashable, Sendable {
    /// The field value.
    let value: JSONValue
    /// The field-level readers that narrow access.
    let readers: [String]?
}

/// OpenReview note content keyed by field name.
struct NoteContent: Hashable, Sendable {
    /// The content fields.
    let fields: [String: ContentField]

    /// Returns a content field by key.
    subscript(key: String) -> ContentField? {
        fields[key]
    }

    /// Returns a field value by key.
    func value(_ key: String) -> JSONValue? {
        fields[key]?.value
    }

    /// The paper title.
    var title: String? {
        value("title")?.stringValue
    }

    /// The paper abstract.
    var abstract: String? {
        value("abstract")?.stringValue
    }

    /// The author names.
    var authors: [String] {
        stringArray("authors")
    }

    /// The author identifiers.
    var authorIDs: [String] {
        stringArray("authorids")
    }

    /// The venue display name.
    var venue: String? {
        value("venue")?.stringValue
    }

    /// The venue identifier.
    var venueID: String? {
        value("venueid")?.stringValue ?? value("venue_id")?.stringValue
    }

    /// The paper keywords.
    var keywords: [String] {
        stringArray("keywords")
    }

    /// The primary area or track.
    var primaryArea: String? {
        value("primary_area")?.stringValue ?? value("primaryArea")?.stringValue
    }

    /// The PDF field value.
    var pdf: String? {
        value("pdf")?.stringValue
    }

    /// Returns a string array field value.
    func stringArray(_ key: String) -> [String] {
        guard let value = value(key) else {
            return []
        }
        if let array = value.arrayValue {
            return array.compactMap(\.stringValue)
        }
        if let string = value.stringValue {
            return string
                .split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        }
        return []
    }

    /// Removes fields whose field-level readers exclude the viewer.
    func redacted(for viewer: ViewerIdentity) -> NoteContent {
        let visible = fields.filter { _, field in
            AccessPolicy.canRead(field: field, viewer: viewer)
        }
        return NoteContent(fields: visible)
    }
}

/// An internal OpenReview note mapped from the generated client.
struct OpenReviewNote: Hashable, Sendable {
    /// The note identifier.
    let id: String
    /// The forum identifier.
    let forum: String?
    /// The parent reply identifier.
    let replyto: String?
    /// The invitations that created the note.
    let invitations: [String]
    /// The submission number.
    let number: Int?
    /// The note domain.
    let domain: String?
    /// The note content.
    let content: NoteContent
    /// The note readers.
    let readers: [String]
    /// The note nonreaders.
    let nonreaders: [String]
    /// The note writers.
    let writers: [String]
    /// The note signatures.
    let signatures: [String]
    /// The creation date.
    let createdAt: Date?
    /// The modification date.
    let modifiedAt: Date?
    /// The publication date.
    let publishedAt: Date?
    /// The deletion date.
    let deletedAt: Date?
    /// The reply count from details.
    let replyCount: Int?
    /// The direct reply count from details.
    let directReplyCount: Int?
    /// Whether the note is writable.
    let writable: Bool?
    /// The note license.
    let license: String?

    /// Whether the note is deleted.
    var isDeleted: Bool {
        deletedAt != nil
    }

    /// The primary invitation identifier.
    var primaryInvitation: String? {
        invitations.first
    }

    /// Returns a readable copy with restricted fields removed.
    func redacted(by viewer: ViewerIdentity) -> OpenReviewNote? {
        guard AccessPolicy.canRead(
            readers: readers,
            nonreaders: nonreaders,
            viewer: viewer
        ) else {
            return nil
        }
        return OpenReviewNote(
            id: id,
            forum: forum,
            replyto: replyto,
            invitations: invitations,
            number: number,
            domain: domain,
            content: content.redacted(for: viewer),
            readers: readers,
            nonreaders: nonreaders,
            writers: writers,
            signatures: signatures,
            createdAt: createdAt,
            modifiedAt: modifiedAt,
            publishedAt: publishedAt,
            deletedAt: deletedAt,
            replyCount: replyCount,
            directReplyCount: directReplyCount,
            writable: writable,
            license: license
        )
    }
}

extension NoteContent {
    /// Maps a generated content schema to note content.
    static func from(_ schema: Components.Schemas.ContentSchema?) -> NoteContent {
        guard let schema else {
            return NoteContent(fields: [:])
        }
        var fields: [String: ContentField] = [:]
        for (key, payload) in schema.additionalProperties {
            let value = jsonValue(from: payload.value)
            let readers = fieldReaders(from: payload.readers)
            fields[key] = ContentField(value: value, readers: readers)
        }
        return NoteContent(fields: fields)
    }

    /// Maps a generated content value.
    private static func jsonValue(
        from payload: Components.Schemas.ContentSchema.AdditionalPropertiesPayload.ValuePayload?
    ) -> JSONValue {
        guard let payload else {
            return .null
        }
        if let value = payload.value1 {
            return .string(value)
        }
        if let value = payload.value3 {
            return .bool(value)
        }
        if let value = payload.value2 {
            return .number(value)
        }
        if let value = payload.value4 {
            return JSONValue.from(value)
        }
        if let value = payload.value5 {
            return JSONValue.from(value)
        }
        return .null
    }

    /// Maps generated field readers.
    private static func fieldReaders(
        from payload: Components.Schemas.ContentSchema.AdditionalPropertiesPayload.ReadersPayload?
    ) -> [String]? {
        guard let payload else {
            return nil
        }
        if let values = payload.value2 {
            return values
        }
        guard let value = payload.value1 else {
            return nil
        }
        let converted = JSONValue.from(value)
        if let array = converted.arrayValue {
            return array.compactMap(\.stringValue)
        }
        return converted.objectValue?["value"]?.arrayValue?.compactMap(\.stringValue)
    }
}

extension OpenReviewNote {
    /// Maps a generated note, returning nil when the identifier is missing.
    static func from(_ note: Components.Schemas.Note) -> OpenReviewNote? {
        guard let id = note.id?.value1, !id.isEmpty else {
            return nil
        }
        return OpenReviewNote(
            id: id,
            forum: note.forum,
            replyto: note.replyto,
            invitations: note.invitations ?? [],
            number: note.number,
            domain: note.domain,
            content: NoteContent.from(note.content),
            readers: note.readers ?? [],
            nonreaders: note.nonreaders ?? [],
            writers: note.writers ?? [],
            signatures: note.signatures ?? [],
            createdAt: date(note.cdate ?? note.tcdate),
            modifiedAt: date(note.mdate ?? note.tmdate),
            publishedAt: date(note.pdate ?? note.cdate ?? note.tcdate),
            deletedAt: date(note.ddate),
            replyCount: note.details?.replyCount,
            directReplyCount: note.details?.directReplyCount,
            writable: note.details?.writable,
            license: note.license
        )
    }

    /// Converts millisecond timestamps to dates.
    private static func date(_ milliseconds: Int?) -> Date? {
        milliseconds.map { Date(timeIntervalSince1970: Double($0) / 1000) }
    }
}
