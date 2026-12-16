import AltReviewKit
import Foundation
import Testing

@Suite("OpenReview server configuration")
struct OpenReviewServerTests {
    @Test("Servers point at the OpenReview API v2 hosts")
    func serverURLs() {
        #expect(OpenReviewServer.production.url.absoluteString == "https://api2.openreview.net")
        #expect(OpenReviewServer.development.url.absoluteString == "https://devapi2.openreview.net")
        #expect(OpenReviewServer.production.displayName == "OpenReview")
        #expect(OpenReviewServer.development.displayName == "OpenReview Development")
    }

    @Test("Client factory builds clients for each server")
    func clientFactory() {
        let factory = OpenReviewClientFactory()
        _ = factory.makeClient()
        _ = factory.makeClient(server: .development)
    }
}
