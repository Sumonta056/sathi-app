import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo popup saving")
struct TodoPopupSavingTests {
    private let create = TodoPopup.create(listID: "work", due: nil)
    private let editA = TodoPopup.edit(id: "a", fromCalendar: false)

    private func titled(_ title: String) -> TodoEditForm {
        var f = TodoEditForm(listID: "work", due: nil, today: day(2026, 3, 4, 10), calendar: .current)
        f.title = title
        return f
    }

    @Test func aSecondAddWhileSavingWritesOnce() async throws {
        let h = await EngineHarness.pageFixture()
        h.todos.holdsReads = true
        let sut = try PopupFind.card(h, create, form: titled("Milk"))
        try PopupFind.button(sut, "todos.popup.add").tap()
        await waitUntil { h.todos.suspendedReads > 0 }
        try? PopupFind.button(sut, "todos.popup.add").tap()
        try sut.find(viewWithAccessibilityIdentifier: "todos.popup.title").textField().callOnSubmit()
        await PopupFind.settle()
        #expect(h.todos.calls.count == 1)
        h.todos.holdsReads = false
        h.todos.releaseReads()
        await waitUntil { h.engine.todoPopup == nil }
        #expect(h.todos.calls.count == 1)
    }

    @Test(arguments: ["todos.popup.title", "todos.popup.notes"])
    func returnInAFieldSaves(_ id: String) async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, create, form: titled("Milk"))
        try sut.find(viewWithAccessibilityIdentifier: id).textField().callOnSubmit()
        await waitUntil { !h.todos.calls.isEmpty }
        #expect(h.todos.calls == [.added(TodoDraft(listID: "work", title: "Milk", notes: "", due: nil))])
    }

    @Test func returnOnABlankTitleWritesNothing() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.card(h, create).find(viewWithAccessibilityIdentifier: "todos.popup.title").textField().callOnSubmit()
        await PopupFind.settle()
        #expect(h.todos.calls.isEmpty)
        #expect(h.engine.todoPopup == create)
    }

    @Test func aLateSaveNeverClosesALaterPopup() async throws {
        let h = await EngineHarness.pageFixture()
        h.todos.holdsReads = true
        var f = TodoEditForm(todo: PopupFind.todo(h, "a"), calendar: .current)
        f.title = "Alpha 2"
        try PopupFind.button(PopupFind.card(h, editA, form: f), "todos.popup.save").tap()
        await waitUntil { h.todos.suspendedReads > 0 }
        h.engine.closeTodoPopup()
        let later = TodoPopup.edit(id: "b", fromCalendar: false)
        h.engine.openTodoPopup(later)
        h.todos.holdsReads = false
        h.todos.releaseReads()
        await PopupFind.settle()
        #expect(h.engine.todoPopup == later)
        #expect(!h.engine.todoPopupSaving)
    }

    @Test func aLateDeleteNeverClosesALaterPopup() async throws {
        let h = await EngineHarness.pageFixture()
        h.todos.holdsReads = true
        try PopupFind.button(PopupFind.card(h, editA, confirming: true), "todos.popup.confirmDelete").tap()
        await waitUntil { h.todos.suspendedReads > 0 }
        h.engine.closeTodoPopup()
        let later = TodoPopup.create(listID: "inbox", due: nil)
        h.engine.openTodoPopup(later)
        h.todos.holdsReads = false
        h.todos.releaseReads()
        await PopupFind.settle()
        #expect(h.engine.todoPopup == later)
    }

    @Test func whileSavingCancelAndMarkDoneAreOff() async throws {
        let h = await EngineHarness.pageFixture()
        let open = TodoPopup.edit(id: "a", fromCalendar: true)
        let sut = try PopupFind.card(h, open)
        _ = try #require(h.engine.beginTodoPopupWrite())
        let busy = try PopupFind.card(h, open)
        #expect(try PopupFind.button(busy, "todos.popup.cancel").isDisabled())
        #expect(try PopupFind.button(busy, "todos.popup.done").isDisabled())
        #expect(try PopupFind.button(busy, "todos.popup.save").isDisabled())
        try? PopupFind.button(sut, "todos.popup.done").tap()
        try? PopupFind.button(sut, "todos.popup.cancel").tap()
        #expect(h.engine.todoPopup == open)
        #expect(h.todos.calls.isEmpty)
    }

    @Test func whileSavingEscAndTheScrimDoNotClose() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(editA)
        _ = try #require(h.engine.beginTodoPopupWrite())
        let dim = try hosted(TodoPopupHost(), h).inspect().find(MainDim.self)
        try dim.find(ViewType.Color.self).callOnTapGesture()
        try dim.find(ViewType.Button.self).tap()
        #expect(h.engine.todoPopup == editA)
    }

    @Test func savingAnUnchangedEditClosesWithoutAWrite() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.button(PopupFind.card(h, editA), "todos.popup.save").tap()
        await PopupFind.settle()
        #expect(h.engine.todoPopup == nil)
        #expect(h.todos.calls.isEmpty)
    }

    @Test func returnOnAnUnchangedEditClosesWithoutAWrite() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.card(h, editA).find(viewWithAccessibilityIdentifier: "todos.popup.title").textField().callOnSubmit()
        await PopupFind.settle()
        #expect(h.engine.todoPopup == nil)
        #expect(h.todos.calls.isEmpty)
    }

    @Test func anOutsideRenameIsNotOverwrittenByAnUnchangedSave() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(editA)
        h.todos.todosValue = h.todos.todosValue.map { t in
            var t = t
            if t.id == "a" { t.title = "Renamed on the phone" }
            return t
        }
        h.todos.revision += 1
        await h.engine.refreshTodosNow()
        let card = TodoPopupCard(popup: editA, todo: PopupFind.todo(h, "a"))
        try PopupFind.button(hosted(card, h).inspect(), "todos.popup.save").tap()
        await PopupFind.settle()
        #expect(h.todos.calls.isEmpty)
        #expect(h.engine.todoPopup == nil)
    }
}
