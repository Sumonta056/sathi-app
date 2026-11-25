import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo popup edit")
struct TodoPopupEditTests {
    private let popup = TodoPopup.edit(id: "a", fromCalendar: false)

    private func form(_ h: EngineHarness, _ change: (inout TodoEditForm) -> Void) -> TodoEditForm {
        var f = TodoEditForm(todo: PopupFind.todo(h, "a"), calendar: .current)
        change(&f)
        return f
    }

    @Test func fieldsAreFilledFromTheTodo() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, popup)
        #expect(try sut.find(viewWithAccessibilityIdentifier: "todos.popup.title").textField().input() == "Alpha")
        for id in ["todos.popup.save", "todos.popup.cancel", "todos.popup.delete"] {
            #expect(PopupFind.has(sut, id))
        }
        #expect(!PopupFind.has(sut, "todos.popup.add"))
        #expect(!PopupFind.has(sut, "todos.popup.close"))
    }

    @Test func saveIsDisabledForABlankTitle() async throws {
        let h = await EngineHarness.pageFixture()
        let blank = form(h) { $0.title = "  " }
        #expect(try PopupFind.button(PopupFind.card(h, popup, form: blank), "todos.popup.save").isDisabled())
        h.engine.closeTodoPopup()
        #expect(try !PopupFind.button(PopupFind.card(h, popup), "todos.popup.save").isDisabled())
    }

    @Test func saveWritesTheEditAndCloses() async throws {
        let h = await EngineHarness.pageFixture()
        let f = form(h) { $0.title = "Alpha 2" }
        try PopupFind.button(PopupFind.card(h, popup, form: f), "todos.popup.save").tap()
        await waitUntil { !h.todos.calls.isEmpty }
        #expect(h.todos.calls == [.updated("a", f.edit(calendar: .current))])
        await waitUntil { h.engine.todoPopup == nil }
        #expect(h.engine.todoPopup == nil)
    }

    @Test func saveWithAnotherListAlsoMoves() async throws {
        let h = await EngineHarness.pageFixture()
        let f = form(h) { $0.listID = "work" }
        try PopupFind.button(PopupFind.card(h, popup, form: f), "todos.popup.save").tap()
        await waitUntil { h.todos.calls.count == 2 }
        #expect(h.todos.calls == [.updated("a", f.edit(calendar: .current)), .moved("a", "work")])
    }

    @Test func aFailedMoveKeepsThePopupOpen() async throws {
        let h = await EngineHarness.pageFixture()
        h.todos.moveResult = .failed
        let f = form(h) { $0.listID = "work" }
        try PopupFind.button(PopupFind.card(h, popup, form: f), "todos.popup.save").tap()
        await waitUntil { h.todos.calls.count == 2 }
        await PopupFind.settle()
        #expect(h.engine.todoPopup == popup)
    }

    @Test func aFailedSaveKeepsThePopupOpen() async throws {
        let h = await EngineHarness.pageFixture()
        h.todos.nextResult = .failed
        let f = form(h) { $0.title = "Alpha 2" }
        try PopupFind.button(PopupFind.card(h, popup, form: f), "todos.popup.save").tap()
        await waitUntil { !h.todos.calls.isEmpty }
        await PopupFind.settle()
        #expect(h.engine.todoPopup == popup)
    }

    @Test(arguments: [Copywriter.todoMoveFailed, Copywriter.todoSaveFailed])
    func aFailureLineIsShown(_ line: String) async throws {
        let h = await EngineHarness.pageFixture()
        #expect(throws: Never.self) { try PopupFind.card(h, popup, failure: line).find(text: line) }
    }

    @Test func cancelWritesNothingAndCloses() async throws {
        let h = await EngineHarness.pageFixture()
        let f = form(h) { $0.title = "Alpha 2" }
        try PopupFind.button(PopupFind.card(h, popup, form: f), "todos.popup.cancel").tap()
        #expect(h.engine.todoPopup == nil)
        await PopupFind.settle()
        #expect(h.todos.calls.isEmpty)
    }

    @Test func deleteAsksToConfirmFirst() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, popup)
        #expect(Find.lacks(sut, text: Copywriter.todoDeleteConfirm("Alpha")))
        try PopupFind.button(sut, "todos.popup.delete").tap()
        await PopupFind.settle()
        #expect(h.todos.calls.isEmpty)
        #expect(h.engine.todoPopup == popup)
    }

    @Test func confirmingShowsTheQuestionAndKeepAndDelete() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, popup, confirming: true)
        #expect(throws: Never.self) { try sut.find(text: Copywriter.todoDeleteConfirm("Alpha")) }
        #expect(PopupFind.has(sut, "todos.popup.keep"))
        #expect(PopupFind.has(sut, "todos.popup.confirmDelete"))
    }

    @Test func keepWritesNothingAndStaysOpen() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.button(PopupFind.card(h, popup, confirming: true), "todos.popup.keep").tap()
        await PopupFind.settle()
        #expect(h.todos.calls.isEmpty)
        #expect(h.engine.todoPopup == popup)
    }

    @Test func confirmDeleteDeletesAndCloses() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.button(PopupFind.card(h, popup, confirming: true), "todos.popup.confirmDelete").tap()
        await waitUntil { !h.todos.calls.isEmpty }
        #expect(h.todos.calls == [.deleted("a")])
        await waitUntil { h.engine.todoPopup == nil }
        #expect(h.engine.todoPopup == nil)
    }

    @Test func repeatsAndPriorityShowReadOnly() async throws {
        let h = await EngineHarness.pageFixture()
        var t = PopupFind.todo(h, "a")
        t.repeats = true
        t.priority = 1
        let sut = try PopupFind.card(h, popup, todo: t)
        #expect(throws: Never.self) { try sut.find(text: Copywriter.todoRepeats) }
        #expect(throws: Never.self) { try sut.find(text: "High") }
    }

    @Test func aPlainTodoShowsNoFacts() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, .edit(id: "c", fromCalendar: false))
        #expect(try sut.find(viewWithAccessibilityIdentifier: "todos.popup.title").textField().input() == "Charlie")
        #expect(Find.lacks(sut, text: Copywriter.todoRepeats))
        #expect(Find.lacks(sut, text: "High"))
    }
}
