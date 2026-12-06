import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo popup create")
struct TodoPopupCreateTests {
    private let due = TodoDue(date: day(2026, 3, 4), hasTime: false)
    private var popup: TodoPopup { .create(listID: "work", due: due) }

    private func form(_ title: String, notes: String = "") -> TodoEditForm {
        var f = TodoEditForm(listID: "work", due: due, today: day(2026, 3, 4, 10), calendar: .current)
        f.title = title
        f.notes = notes
        return f
    }

    @Test func titleWithNotesStartEmpty() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, popup)
        #expect(try sut.find(viewWithAccessibilityIdentifier: "todos.popup.title").textField().input() == "")
        #expect(try sut.find(viewWithAccessibilityIdentifier: "todos.popup.notes").textField().input() == "")
    }

    @Test func addIsDisabledWhileTheTitleIsBlank() async throws {
        let h = await EngineHarness.pageFixture()
        #expect(try PopupFind.button(PopupFind.card(h, popup), "todos.popup.add").isDisabled())
        h.engine.closeTodoPopup()
        #expect(try PopupFind.button(PopupFind.card(h, popup, form: form("   ")), "todos.popup.add").isDisabled())
    }

    @Test func aTitleEnablesAdd() async throws {
        let h = await EngineHarness.pageFixture()
        #expect(try !PopupFind.button(PopupFind.card(h, popup, form: form("Buy milk")), "todos.popup.add").isDisabled())
    }

    @Test func addWritesTheDraftWithTheListAndDueAndCloses() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.button(PopupFind.card(h, popup, form: form("Buy milk", notes: "Two")), "todos.popup.add").tap()
        await waitUntil { !h.todos.calls.isEmpty }
        #expect(h.todos.calls == [.added(TodoDraft(listID: "work", title: "Buy milk", notes: "Two", due: due))])
        await waitUntil { h.engine.todoPopup == nil }
        #expect(h.engine.todoPopup == nil)
    }

    @Test func addWithNoDueWritesNoDue() async throws {
        let h = await EngineHarness.pageFixture()
        let open = TodoPopup.create(listID: "inbox", due: nil)
        var f = TodoEditForm(listID: "inbox", due: nil, today: day(2026, 3, 4, 10), calendar: .current)
        f.title = "Call"
        try PopupFind.button(PopupFind.card(h, open, form: f), "todos.popup.add").tap()
        await waitUntil { !h.todos.calls.isEmpty }
        #expect(h.todos.calls == [.added(TodoDraft(listID: "inbox", title: "Call", notes: "", due: nil))])
    }

    @Test func aFailedAddKeepsThePopupOpen() async throws {
        let h = await EngineHarness.pageFixture()
        h.todos.nextResult = .failed
        try PopupFind.button(PopupFind.card(h, popup, form: form("Buy milk")), "todos.popup.add").tap()
        await waitUntil { !h.todos.calls.isEmpty }
        await PopupFind.settle()
        #expect(h.engine.todoPopup == popup)
    }

    @Test func cancelWritesNothingAndCloses() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.button(PopupFind.card(h, popup, form: form("Buy milk")), "todos.popup.cancel").tap()
        #expect(h.engine.todoPopup == nil)
        await PopupFind.settle()
        #expect(h.todos.calls.isEmpty)
    }

    @Test func showsTheKeyHint() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, popup)
        #expect(try sut.find(viewWithAccessibilityIdentifier: "todos.popup.hint").text().string() == "↵ Save · Esc Cancel")
    }

    @Test func hasNoDeleteSaveFactsOrCalendarButtons() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, popup)
        #expect(PopupFind.has(sut, "todos.popup.add"))
        for id in ["todos.popup.delete", "todos.popup.save", "todos.popup.done", "todos.popup.reminders", "todos.popup.close"] {
            #expect(!PopupFind.has(sut, id))
        }
        #expect(Find.lacks(sut, text: Copywriter.todoRepeats))
    }

    @Test func offersEveryEditableListButNotAReadOnlyOne() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, popup)
        #expect(PopupFind.has(sut, "todos.edit.list.inbox"))
        #expect(PopupFind.has(sut, "todos.edit.list.work"))
        #expect(!PopupFind.has(sut, "todos.edit.list.ro"))
    }
}
