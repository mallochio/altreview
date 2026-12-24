@testable import altreview
import Foundation
import Testing

struct SafeContentTests {
    @Test func keepsTextAroundBareLessThan() {
        let body = String(repeating: "The ablation isolates the routing term. ", count: 250)
        let review = "The gain is significant (p < 0.05).\n\n\(body)\n> The method does not scale."
        #expect(SafeContent.plainText(review) == review)
    }

    @Test func sanitizesManyBareLessThanInLinearTime() {
        let input = String(repeating: "x < y ", count: 20000)
        let start = ContinuousClock.now
        let output = SafeContent.plainText(input)
        #expect(ContinuousClock.now - start < .seconds(1))
        #expect(output.hasPrefix("x < y x < y "))
    }

    @Test(arguments: [
        ("<b>bold</b> text", "bold text"),
        ("<https://evil.example>", ""),
        ("<!-- hidden -->shown", "shown"),
        ("<<b>https://evil.example>", "< https://evil.example>"),
        ("<\u{200B}a href=x>link", "link"),
        ("x<y", "x<y"),
    ])
    func stripsTagsAndAutolinks(input: String, expected: String) {
        #expect(SafeContent.plainText(input) == expected)
    }
}
