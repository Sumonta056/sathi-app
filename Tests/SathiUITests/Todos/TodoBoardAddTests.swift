import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo board add")
struct TodoBoardAddTests {
    private final class Box { var got: [String] = [] }

    @Test func tappingAPlusSendsItsListID() async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        let box = Box()
        let board = TodoBoard(
            sections: h.engine.todoPage(.smart(.all)).sections,
            reorder: .constant(TodoReorder())
        ) { box.got.append($0) }
        let sut = try hosted(board, h).inspect()
        try Find.button(sut, label: "Add to-do to Work").tap()
        try Find.button(sut, label: "Add to-do to Inbox").tap()
        #expect(box.got == ["work", "inbox"])
    }

    @Test func onlyARealWidthKeepsThePlacement() {
        let kept = TodoBoardLayout.Cache(ids: ["a", "b"], columns: 2, assign: [1, 0])
        #expect(TodoBoardLayout.previous(kept, ids: ["a", "b"], columns: 2, real: true) == [1, 0])
        #expect(TodoBoardLayout.previous(kept, ids: ["a", "b"], columns: 2, real: false) == nil)
        #expect(TodoBoardLayout.previous(kept, ids: ["b", "a"], columns: 2, real: true) == nil)
        #expect(TodoBoardLayout.previous(kept, ids: ["a", "b"], columns: 3, real: true) == nil)
    }

    @Test func aProbeWidthNeverSeedsThePlacement() {
        let empty = TodoBoardLayout.Cache()
        let probe = TodoBoardLayout.stored(empty, ids: ["a", "b"], columns: 2, assign: [0, 0], real: false)
        #expect(probe.assign.isEmpty)
        let real = TodoBoardLayout.stored(empty, ids: ["a", "b"], columns: 2, assign: [0, 1], real: true)
        #expect(real.assign == [0, 1])
    }
}
