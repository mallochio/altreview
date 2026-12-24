@testable import AltReviewKit
import Foundation
import Testing

@Suite("Live discussion tree building")
struct LiveMappingTests {
    @Test("Discussion tree builds a 2,000-deep chain in order on a 512 KB stack and surfaces parent loops")
    func deepChainAndLoops() {
        func node(_ id: String, _ parent: String?, _ second: Double) -> CommentNode {
            CommentNode(
                id: id, forumID: "F", parentID: parent, author: "A", body: "",
                createdAt: Date(timeIntervalSince1970: second)
            )
        }
        let chain = (0 ..< 2000).map { node("c\($0)", $0 == 0 ? nil : "c\($0 - 1)", Double($0)) }
        nonisolated(unsafe) var seen: [String] = []
        let done = DispatchSemaphore(value: 0)
        let thread = Thread {
            var level = LiveMapping.buildTree(from: chain.shuffled())
            while let only = level.first, level.count == 1 {
                seen.append(only.id)
                level = only.replies
            }
            done.signal()
        }
        thread.stackSize = 512 * 1024
        thread.start()
        done.wait()
        #expect(seen == chain.map(\.id))
        let loops = LiveMapping.buildTree(from: [
            node("a", nil, 1), node("b", "a", 2),
            node("y", "x", 4), node("x", "y", 3), node("z", "x", 2.5),
        ])
        #expect(loops.map(\.id) == ["a", "x"])
        #expect(loops[0].replies.map(\.id) == ["b"])
        #expect(loops[1].replies.map(\.id) == ["z", "y"])
        #expect(loops[1].replies[1].replies.isEmpty)
    }
}
