import Foundation

/// The signed-in OpenReview identity used for access checks.
struct ViewerIdentity: Hashable, Sendable {
    /// The stable OpenReview profile identifier.
    let profileID: String
    /// The confirmed email addresses.
    let emails: [String]
    /// The group identifiers the viewer belongs to.
    let groups: [String]

    /// Creates a viewer identity.
    init(profileID: String, emails: [String] = [], groups: [String] = []) {
        self.profileID = profileID
        self.emails = emails
        self.groups = groups
    }

    /// Whether the viewer has a stable profile identifier.
    var isAuthenticated: Bool {
        !profileID.isEmpty
    }

    /// The identifiers used to match OpenReview readers.
    var identifiers: Set<String> {
        var result = Set<String>()
        if !profileID.isEmpty {
            result.insert(profileID)
        }
        for email in emails {
            result.insert(email)
            result.insert(email.lowercased())
        }
        for group in groups {
            result.insert(group)
        }
        return result
    }
}

/// Enforces OpenReview readers and nonreaders locally.
enum AccessPolicy {
    /// Returns whether a viewer can read a note or field.
    static func canRead(
        readers: [String],
        nonreaders: [String],
        viewer: ViewerIdentity
    ) -> Bool {
        guard viewer.isAuthenticated else {
            return false
        }
        let identifiers = viewer.identifiers
        if nonreaders.contains(where: { isPublicToken($0) || matches($0, identifiers) }) {
            return false
        }
        if readers.contains(where: isPublicToken) {
            return true
        }
        return readers.contains { matches($0, identifiers) }
    }

    /// Returns whether a viewer can read a restricted content field.
    static func canRead(field: ContentField, viewer: ViewerIdentity) -> Bool {
        guard let readers = field.readers else {
            return true
        }
        return canRead(readers: readers, nonreaders: [], viewer: viewer)
    }

    /// Returns whether a token grants public access.
    private static func isPublicToken(_ value: String) -> Bool {
        let lower = value.lowercased()
        return lower == "everyone" || lower == "all"
    }

    /// Returns whether a rule matches the viewer identifiers.
    private static func matches(_ rule: String, _ identifiers: Set<String>) -> Bool {
        identifiers.contains(rule) || identifiers.contains(rule.lowercased())
    }
}
