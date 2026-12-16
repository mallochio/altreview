@testable import AltReviewKit
import Foundation

func encodeJSON(_ object: Any) -> String {
    let data = try! JSONSerialization.data(withJSONObject: object)
    return String(decoding: data, as: UTF8.self)
}

func makePaperJSON(
    id: String,
    title: String = "Live Paper",
    readers: [String] = ["everyone"],
    nonreaders: [String] = [],
    contentOverrides: [String: Any] = [:]
) -> String {
    var content: [String: Any] = [
        "title": ["value": title],
        "abstract": ["value": "Synthetic live abstract."],
        "authors": ["value": ["A. Author", "B. Author"]],
        "authorids": ["value": ["~A_Author1", "~B_Author2"]],
        "venue": ["value": "Live Venue"],
        "venueid": ["value": "LiveVenue"],
        "keywords": ["value": ["agents", "efficiency"]],
        "pdf": ["value": "/pdf/live.pdf"],
    ]
    for (key, value) in contentOverrides {
        content[key] = value
    }
    let note: [String: Any] = [
        "id": id,
        "forum": id,
        "invitations": ["LiveVenue/-/Submission"],
        "number": 1,
        "content": content,
        "readers": readers,
        "nonreaders": nonreaders,
        "writers": ["LiveVenue"],
        "signatures": ["LiveVenue/Authors"],
        "cdate": 1_767_225_600_000,
        "pdate": 1_767_225_600_000,
        "details": ["replyCount": 2],
    ]
    return encodeJSON(note)
}

func makeCommentJSON(
    id: String,
    forum: String,
    parent: String?,
    body: String,
    signatures: [String] = ["~Reviewer1"]
) -> String {
    var note: [String: Any] = [
        "id": id,
        "forum": forum,
        "invitations": ["LiveVenue/Submission1/-/Official_Comment"],
        "content": ["comment": ["value": body]],
        "readers": ["everyone"],
        "writers": ["LiveVenue"],
        "signatures": signatures,
        "cdate": 1_767_225_600_000,
    ]
    if let parent {
        note["replyto"] = parent
    }
    return encodeJSON(note)
}

func makeNotesResponse(_ notes: [String]) -> String {
    "{\"count\":\(notes.count),\"notes\":[\(notes.joined(separator: ","))]}"
}

func makeGroupJSON(
    id: String,
    title: String = "Live Venue",
    submissionID: String? = "LiveVenue/-/Submission"
) -> String {
    var content: [String: Any] = [
        "title": ["value": title],
        "subtitle": ["value": "LV"],
    ]
    if let submissionID {
        content["submission_id"] = ["value": submissionID]
        content["submission_venue_id"] = ["value": "\(id)/Submission"]
    }
    let group: [String: Any] = [
        "id": id,
        "description": "Synthetic live venue group.",
        "content": content,
    ]
    return encodeJSON(group)
}

func makeGroupResponse(_ groups: [String]) -> String {
    "{\"count\":\(groups.count),\"groups\":[\(groups.joined(separator: ","))]}"
}

func makeVenuesResponse(_ groups: [String]) -> String {
    "{\"count\":\(groups.count),\"venues\":[\(groups.joined(separator: ","))]}"
}

func makeInvitationsResponse(_ invitations: [String]) -> String {
    "{\"count\":\(invitations.count),\"invitations\":[\(invitations.joined(separator: ","))]}"
}

func makeSubmissionInvitationJSON(
    id: String = "LiveVenue/-/Submission",
    readers: [String] = ["everyone"]
) -> String {
    let fields: [String: Any] = [
        "title": [
            "order": 1,
            "description": "Title",
            "value": ["param": ["type": "string", "maxLength": 250]],
        ],
        "abstract": [
            "order": 2,
            "description": "Abstract",
            "value": ["param": ["type": "string", "input": "textarea", "maxLength": 5000]],
        ],
        "authors": [
            "order": 3,
            "description": "Authors",
            "value": ["param": ["type": "author{}"]],
        ],
        "consent": [
            "order": 4,
            "description": "Consent",
            "value": ["param": [
                "type": "string",
                "input": "checkbox",
                "enum": ["I agree"],
            ]],
        ],
        "pdf": [
            "order": 5,
            "description": "PDF",
            "value": ["param": [
                "type": "file",
                "extensions": ["pdf"],
                "maxSize": 20,
            ]],
        ],
    ]
    let edit: [String: Any] = [
        "signatures": ["${3/signatures}"],
        "note": [
            "content": fields,
            "readers": readers,
            "writers": ["LiveVenue"],
            "signatures": ["${3/signatures}"],
        ],
    ]
    let invitation: [String: Any] = [
        "id": id,
        "description": "Submit to Live Venue",
        "duedate": 1_780_000_000_000,
        "edit": edit,
    ]
    return encodeJSON(invitation)
}

func makeReplyInvitationJSON(
    id: String = "LiveVenue/Submission1/-/Official_Comment"
) -> String {
    let fields: [String: Any] = [
        "comment": [
            "order": 1,
            "description": "Your comment.",
            "value": ["param": [
                "type": "string",
                "maxLength": 5000,
                "input": "textarea",
            ]],
        ],
    ]
    let edit: [String: Any] = [
        "signatures": ["${3/signatures}"],
        "note": [
            "content": fields,
            "readers": ["everyone"],
            "writers": ["LiveVenue"],
            "signatures": ["${3/signatures}"],
        ],
    ]
    let invitation: [String: Any] = [
        "id": id,
        "description": "Official comment",
        "edit": edit,
    ]
    return encodeJSON(invitation)
}

func makeEditResponse(id: String) -> String {
    "{\"id\":\"\(id)\"}"
}

func makeUploadResponse(url: String) -> String {
    "{\"url\":\"\(url)\"}"
}

func makeErrorResponse(status: Int, name: String, message: String) -> String {
    encodeJSON([
        "status": status,
        "name": name,
        "message": message,
    ])
}
