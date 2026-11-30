import Foundation
@testable import SathiUI
import Testing

private func web(_ s: String) -> URL { URL(string: s)! }

@Suite("Todo link merge")
struct TodoLinkMergeTests {
    private let own = URL(string: "https://example.com/own")!
    private let attachment = URL(string: "https://example.com/shared")!

    @Test func theOwnUrlWins() {
        #expect(EventKitTodoStore.link(own: own, attachment: attachment) == own)
    }

    @Test func withoutAnOwnUrlTheAttachmentIsUsed() {
        #expect(EventKitTodoStore.link(own: nil, attachment: attachment) == attachment)
    }

    @Test func theOwnUrlIsKeptWithoutAnAttachment() {
        #expect(EventKitTodoStore.link(own: own, attachment: nil) == own)
    }

    @Test func neitherGivesNil() {
        #expect(EventKitTodoStore.link(own: nil, attachment: nil) == nil)
    }

    @Test func aCompleteReadReplacesTheLastLinks() {
        let old = ["a": web("https://a.com"), "gone": web("https://g.com")]
        let read = RemindersLinkRead(readable: true, complete: true, links: ["a": web("https://a2.com")])
        #expect(EventKitTodoStore.mergedLinks(previous: old, read: read) == read.links)
    }

    @Test func anIncompleteReadKeepsTheLastLinksAndAddsTheNewOnes() {
        let old = ["a": web("https://a.com"), "b": web("https://b.com")]
        let read = RemindersLinkRead(readable: true, complete: false, links: ["b": web("https://b2.com")])
        #expect(EventKitTodoStore.mergedLinks(previous: old, read: read) == ["a": web("https://a.com"), "b": web("https://b2.com")])
    }
}
