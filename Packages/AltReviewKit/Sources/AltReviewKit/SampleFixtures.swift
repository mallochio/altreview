import Foundation

/// Public synthetic fixtures for sample mode and tests.
public enum SampleFixtures {
    /// The topic filter labels.
    public static let topics: [String] = ["All", "Efficiency", "Agents", "Retrieval", "HCI"]

    /// The six synthetic papers.
    public static var papers: [Paper] { SamplePaperFixtures.papers }

    /// The six synthetic tasks t1 through t6.
    public static var tasks: [TaskItem] { SampleTaskFixtures.tasks }

    /// The four fictional venues.
    public static var venues: [Venue] { SampleVenueFixtures.venues }

    /// The venue-specific submission forms.
    public static var forms: [VenueForm] { SampleVenueFixtures.forms }

    /// Returns one synthetic paper by identifier.
    public static func paper(id: String) -> Paper? {
        SamplePaperFixtures.papers.first { $0.id == id }
    }

    /// Returns one fictional venue by identifier.
    public static func venue(id: String) -> Venue? {
        SampleVenueFixtures.venues.first { $0.id == id }
    }

    /// Returns one venue form by venue identifier.
    public static func form(venueID: String) -> VenueForm? {
        SampleVenueFixtures.forms.first { $0.venueID == venueID }
    }

    /// Returns the threaded discussion for a paper.
    public static func discussion(forumID: String) -> [CommentNode] {
        guard let paper = paper(id: forumID) else {
            return []
        }
        return SampleDiscussionFixtures.discussion(for: paper)
    }

    /// Returns the selectable reply audiences for a paper.
    public static func replyAudiences(forumID: String) -> [WriteAudience] {
        SampleDiscussionFixtures.replyAudiences(for: forumID)
    }

    /// Returns valid minimal synthetic PDF bytes for a paper.
    public static func pdf(paperID: String) -> Data? {
        guard let paper = paper(id: paperID), paper.pdfAvailable else {
            return nil
        }
        return SamplePDF.make(title: paper.title)
    }
}
