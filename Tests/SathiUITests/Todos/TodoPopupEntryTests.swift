import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
@testable import ViewInspector

private let entryToday = TodoDue(date: day(2026, 3, 4), hasTime: false)

private let entryPages: [(TodoSelection, TodoPopup)] = [
    (.smart(.today), .create(listID: "inbox", due: entryToday)),
    (.smart(.scheduled), .create(listID: "inbox", due: entryToday)),
    (.smart(.all), .create(listID: "inbox", due: nil)),
    (.smart(.completed), .create(listID: "inbox", due: nil)),
    (.list("inbox"), .create(listID: "inbox", due: nil)),
    (.list("work"), .create(listID: "work", due: nil)),
    (.list("ro"), .create(listID: "inbox", due: nil))
]

@MainActor
@Suite("Todo popup entry points")
struct TodoPopupEntryTests {
    private func column(_ h: EngineHarness, _ sel: TodoSelection) throws -> InspectableView<ViewType.ClassifiedView> {
        try hosted(TodoItemsColumn(selection: sel), h).inspect()
    }

    private func newButton(_ h: EngineHarness, _ sel: TodoSelection) throws -> InspectableView<ViewType.Button> {
        try PopupFind.button(column(h, sel), "todos.header.new")
    }

    static func shortcut(_ button: InspectableView<ViewType.Button>) throws -> KeyboardShortcut? {
        try button.modifierAttribute(
            modifierName: "KeyboardShortcutPickerOptionTraitKey",
            path: "modifier|value", type: KeyboardShortcut?.self, call: "keyboardShortcut"
        )
    }

    @Test(arguments: 0 ..< entryPages.count)
    func theNewButtonShowsOnEveryPageAndOpensTheCreatePopup(_ index: Int) async throws {
        let (sel, expected) = entryPages[index]
        let h = await EngineHarness.pageFixture()
        #expect(h.engine.newTodoPopup(sel, chosen: nil) == expected)
        let button = try newButton(h, sel)
        #expect(!button.isDisabled())
        try button.tap()
        #expect(h.engine.todoPopup == expected)
    }

    @Test func theNewButtonShowsOnTheBoard() async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        try newButton(h, .smart(.all)).tap()
        #expect(h.engine.todoPopup == .create(listID: "inbox", due: nil))
    }

    @Test func theNewButtonLivesInTheHeader() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try hosted(TodoItemsHeader(page: h.engine.todoPage(.list("inbox")), accent: Night.text, showCompleted: .constant(false)), h)
            .inspect()
        try PopupFind.button(sut, "todos.header.new").tap()
        #expect(h.engine.todoPopup == .create(listID: "inbox", due: nil))
    }

    @Test func theNewButtonHasCommandKeyN() async throws {
        let h = await EngineHarness.pageFixture()
        let shortcut = try #require(try Self.shortcut(newButton(h, .list("inbox"))))
        #expect(shortcut.key.character == "n")
        #expect(shortcut.modifiers == .command)
    }

    @Test func theNewButtonIsDisabledWithNoWritableList() async throws {
        let h = await EngineHarness.todosReady(lists: [makeReadOnlyTodoList("ro")], items: [makeTodo("e", "Echo", list: "ro")])
        for sel in [TodoSelection.list("ro"), .smart(.all), .smart(.today)] {
            let button = try newButton(h, sel)
            #expect(button.isDisabled())
            try? button.tap()
            #expect(h.engine.todoPopup == nil)
        }
    }

    @Test(arguments: 0 ..< entryPages.count)
    func noPageHasAnInlineAddField(_ index: Int) async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try column(h, entryPages[index].0)
        for id in ["todos.add.field", "todos.add.stack", "todos.add.button", "todos.add.due"] {
            #expect(!PopupFind.has(sut, id))
        }
    }

    @Test func theBoardHasNoInlineAddField() async throws {
        let h = await EngineHarness.pageFixture(allView: .board)
        let sut = try column(h, .smart(.all))
        #expect(!PopupFind.has(sut, "todos.add.field"))
        #expect(!PopupFind.has(sut, "todos.add.stack"))
    }

    @Test func aRowTapOpensTheEditPopup() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try column(h, .list("inbox"))
        try sut.find(viewWithAccessibilityIdentifier: "todos.row.a").callOnTapGesture()
        #expect(h.engine.todoPopup == .edit(id: "a", fromCalendar: false))
    }

    @Test func aReadOnlyRowTapOpensTheEditPopup() async throws {
        let h = await EngineHarness.pageFixture()
        try column(h, .list("ro")).find(viewWithAccessibilityIdentifier: "todos.row.e").callOnTapGesture()
        #expect(h.engine.todoPopup == .edit(id: "e", fromCalendar: false))
    }

    @Test func aRowTapInAllOpensTheEditPopupOfThatRow() async throws {
        let h = await EngineHarness.pageFixture()
        try column(h, .smart(.all)).find(viewWithAccessibilityIdentifier: "todos.row.b").callOnTapGesture()
        #expect(h.engine.todoPopup == .edit(id: "b", fromCalendar: false))
    }

    @Test func aRowTapKeepsTheRowAndShowsNoInlineEditCard() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try column(h, .list("inbox"))
        try sut.find(viewWithAccessibilityIdentifier: "todos.row.a").callOnTapGesture()
        #expect(h.engine.todoPopup == .edit(id: "a", fromCalendar: false))
        let after = try column(h, .list("inbox"))
        #expect(PopupFind.has(after, "todos.row.a"))
        #expect(!PopupFind.has(after, "todos.edit.title"))
        #expect(!PopupFind.has(after, "todos.popup.title"))
    }
}
