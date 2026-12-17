@testable import AltReviewKit
import Foundation
import Testing

func expectAltReviewError(
    _ operation: () async throws -> Void,
    equals expected: AltReviewError
) async {
    do {
        try await operation()
        Issue.record("Expected \(expected) but operation succeeded.")
    } catch let error as AltReviewError {
        #expect(error == expected)
    } catch {
        Issue.record("Unexpected error: \(error)")
    }
}

func expectCapabilityUnavailable(
    _ operation: () async throws -> Void,
    feature: Feature,
    state: CapabilityState
) async {
    await expectAltReviewError(operation, equals: .capabilityUnavailable(feature, state))
}

final class TestClock: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Date

    init(_ value: Date) {
        self.value = value
    }

    var now: Date {
        lock.lock()
        defer { lock.unlock() }
        return value
    }

    func advance(_ seconds: TimeInterval) {
        lock.lock()
        value = value.addingTimeInterval(seconds)
        lock.unlock()
    }
}

func makeLiveService(
    transport: MockTransport,
    configuration: ServiceConfiguration,
    viewer: ViewerIdentity = ViewerIdentity(profileID: "~Viewer1"),
    retryPolicy: RetryPolicy = RetryPolicy(maxAttempts: 1, sleep: { _ in })
) -> LiveOpenReviewService {
    LiveOpenReviewService(
        dependencies: LiveServiceDependencies(
            server: .production,
            transport: transport,
            accessToken: "sample-token",
            viewer: viewer,
            configuration: configuration,
            retryPolicy: retryPolicy,
            now: { Date(timeIntervalSince1970: 1_780_000_000) },
            makeToken: { "sample-token" },
            makeKey: { "sample-key" },
            makeID: { "sample-id" }
        )
    )
}

func approvedReadConfig() -> ServiceConfiguration {
    ServiceConfiguration(liveReadsApproved: true)
}

func approvedWriteConfig() -> ServiceConfiguration {
    ServiceConfiguration(
        liveReadsApproved: true,
        liveWritesApproved: true,
        attachmentUploadsApproved: true
    )
}
