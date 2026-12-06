import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo popup board entry points")
struct TodoPopupBoardEntryTests {
    private func board(_ h: EngineHarness) throws -> InspectableView<ViewType.ClassifiedView> {
        try hosted(TodoItemsColumn(selection: .smart(.all)), h).inspect()
    }

    @Test(arguments: ["work", "inbox"])
    func aColumnPlusOpensACreatePopupInThatList(_ id: String) async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        let due = h.engine.todoPage(.smart(.all)).defaultDue
        try PopupFind.button(board(h), "todos.board.add." + id).tap()
        #expect(h.engine.todoPopup == .create(listID: id, due: due))
    }

    @Test func aColumnPlusOnAllStartsWithNoDue() async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        try PopupFind.button(board(h), "todos.board.add.work").tap()
        #expect(h.engine.todoPopup == .create(listID: "work", due: nil))
    }

    @Test func aReadOnlyColumnHasNoPlus() async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        #expect(try !PopupFind.has(board(h), "todos.board.add.ro"))
    }

    @Test func aBoardRowTapOpensTheEditPopup() async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        try board(h).find(viewWithAccessibilityIdentifier: "todos.row.b").callOnTapGesture()
        #expect(h.engine.todoPopup == .edit(id: "b", fromCalendar: false))
    }

    @Test func aReadOnlyBoardRowTapOpensTheEditPopup() async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        try board(h).find(viewWithAccessibilityIdentifier: "todos.row.e").callOnTapGesture()
        #expect(h.engine.todoPopup == .edit(id: "e", fromCalendar: false))
    }

    @Test func aBoardRowTapShowsNoInlineEditCard() async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        try board(h).find(viewWithAccessibilityIdentifier: "todos.row.a").callOnTapGesture()
        #expect(h.engine.todoPopup == .edit(id: "a", fromCalendar: false))
        let after = try board(h)
        #expect(PopupFind.has(after, "todos.row.a"))
        #expect(!PopupFind.has(after, "todos.edit.title"))
    }

    @Test func theBoardIsBuiltWithoutAnEditingBinding() async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        var got: [String] = []
        let view = TodoBoard(sections: h.engine.todoPage(.smart(.all)).sections, reorder: .constant(TodoReorder())) { got.append($0) }
        let sut = try hosted(view, h).inspect()
        try sut.find(viewWithAccessibilityIdentifier: "todos.row.d").callOnTapGesture()
        #expect(h.engine.todoPopup == .edit(id: "d", fromCalendar: false))
        #expect(got.isEmpty)
    }
}
