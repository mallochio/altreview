import Foundation

/// A paper in the feed or search results.
public struct Paper: Identifiable, Hashable, Codable, Sendable {
    /// The OpenReview note identifier.
    public let id: String
    /// The forum identifier when different from the note identifier.
    public let forumID: String?
    /// The paper title.
    public let title: String
    /// The author display names.
    public let authors: [String]
    /// The paper abstract.
    public let abstract: String
    /// The venue display name.
    public let venue: String
    /// The venue identifier.
    public let venueID: String?
    /// The paper keywords.
    public let keywords: [String]
    /// The primary area or track.
    public let primaryArea: String?
    /// The submission number.
    public let submissionNumber: Int?
    /// The publication or creation date.
    public let publishedDate: Date?
    /// Whether a PDF is available.
    public let pdfAvailable: Bool
    /// The note readers.
    public let readers: [String]
    /// The note nonreaders.
    public let nonreaders: [String]
    /// Sample-only presentation fields.
    public let editorial: PaperEditorial?
    /// The forum's reply count when the service reported one with the paper.
    public var replyCount: Int?

    /// Creates a paper value.
    public init(
        id: String,
        forumID: String? = nil,
        title: String,
        authors: [String] = [],
        abstract: String = "",
        venue: String = "",
        venueID: String? = nil,
        keywords: [String] = [],
        primaryArea: String? = nil,
        submissionNumber: Int? = nil,
        publishedDate: Date? = nil,
        pdfAvailable: Bool = false,
        readers: [String] = [],
        nonreaders: [String] = [],
        editorial: PaperEditorial? = nil,
        replyCount: Int? = nil
    ) {
        self.id = id
        self.forumID = forumID
        self.title = title
        self.authors = authors
        self.abstract = abstract
        self.venue = venue
        self.venueID = venueID
        self.keywords = keywords
        self.primaryArea = primaryArea
        self.submissionNumber = submissionNumber
        self.publishedDate = publishedDate
        self.pdfAvailable = pdfAvailable
        self.readers = readers
        self.nonreaders = nonreaders
        self.editorial = editorial
        self.replyCount = replyCount
    }
}

/// Synthetic presentation fields used only in sample mode.
public struct PaperEditorial: Hashable, Codable, Sendable {
    /// The editorial topic.
    public let topic: String
    /// The short editorial gist.
    public let gist: String
    /// The abstract split into paragraphs.
    public let abstractParagraphs: [String]
    /// The key points shown beside the abstract.
    public let keyPoints: [String]
    /// The estimated reading time in minutes.
    public let readingMinutes: Int
    /// The cover index from 0 through 4.
    public let coverIndex: Int

    /// Creates editorial presentation fields.
    public init(
        topic: String,
        gist: String,
        abstractParagraphs: [String],
        keyPoints: [String],
        readingMinutes: Int,
        coverIndex: Int
    ) {
        self.topic = topic
        self.gist = gist
        self.abstractParagraphs = abstractParagraphs
        self.keyPoints = keyPoints
        self.readingMinutes = readingMinutes
        self.coverIndex = coverIndex
    }
}

/// A feed or search request.
public struct FeedQuery: Equatable, Sendable {
    /// The optional venue filter.
    public var venueID: String?
    /// The optional search text.
    public var searchText: String?
    /// The optional topic or keyword filter.
    public var topic: String?
    /// The maximum number of results.
    public var limit: Int
    /// The optional pagination cursor.
    public var cursor: String?

    /// Creates a feed query.
    public init(
        venueID: String? = nil,
        searchText: String? = nil,
        topic: String? = nil,
        limit: Int = 20,
        cursor: String? = nil
    ) {
        self.venueID = venueID
        self.searchText = searchText
        self.topic = topic
        self.limit = limit
        self.cursor = cursor
    }

    /// Applies feed filters to papers already available on the device, ignoring pagination.
    public func filterLocalPapers(_ papers: [Paper]) -> [Paper] {
        let search = searchText?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        let topic = topic?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        return papers.filter { paper in
            if let venueID, !venueID.isEmpty, paper.venueID != venueID { return false }
            if !topic.isEmpty, topic != "all", paper.editorial?.topic.lowercased() != topic,
               !paper.keywords.contains(where: { $0.lowercased() == topic }) { return false }
            if search.isEmpty { return true }
            let fields = [paper.title, paper.abstract, paper.venue, paper.editorial?.gist ?? ""] + paper.authors + paper.keywords
            return fields.contains { $0.lowercased().contains(search) }
        }
    }
}

/// A page of results with an optional total and next cursor.
public struct Page<Item: Hashable & Sendable>: Sendable {
    /// The items on this page.
    public let items: [Item]
    /// The total count when known.
    public let totalCount: Int?
    /// The cursor for the next page when more results exist.
    public let nextCursor: String?

    /// Creates a page of results.
    public init(items: [Item], totalCount: Int? = nil, nextCursor: String? = nil) {
        self.items = items
        self.totalCount = totalCount
        self.nextCursor = nextCursor
    }
}
