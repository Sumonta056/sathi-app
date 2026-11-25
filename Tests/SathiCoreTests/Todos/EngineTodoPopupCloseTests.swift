import Combine
import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("EngineTodoPopupClose")
struct EngineTodoPopupCloseTests {
    static let popups = [
        TodoPopup.create(listID: "inbox", due: nil),
        TodoPopup.edit(id: "a", fromCalendar: false)
    ]

    @Test(arguments: popups)
    func losingAccessClosesThePopup(_ popup: TodoPopup) async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(popup)
        try #require(h.engine.todoPopup == popup)
        h.todos.access = .denied
        await h.engine.refreshTodosNow()
        #expect(h.engine.todoPopup == nil)
    }

    @Test(arguments: popups)
    func turningTodosOffInPrefsClosesThePopup(_ popup: TodoPopup) async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(popup)
        try #require(h.engine.todoPopup == popup)
        h.engine.data.prefs.todos.isOn = false
        #expect(h.engine.todoPopup == nil)
    }

    @Test func closingWithNoPopupPublishesNothing() async {
        let h = await EngineHarness.pageFixture()
        var sends = 0
        let sub = h.engine.objectWillChange.sink { sends += 1 }
        h.engine.closeTodoPopup()
        sub.cancel()
        #expect(sends == 0)
    }

    @Test(arguments: ["ro", "gone"])
    func aCreateInAListSathiCannotWriteIsIgnored(_ listID: String) async {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(.create(listID: listID, due: nil))
        #expect(h.engine.todoPopup == nil)
    }

    @Test func aCreateClosesWhenItsListIsRemoved() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(.create(listID: "work", due: nil))
        try #require(h.engine.todoPopup != nil)
        h.todos.listsValue.removeAll { $0.id == "work" }
        h.todos.revision += 1
        await h.engine.refreshTodosNow()
        #expect(h.engine.todoPopup == nil)
    }

    @Test func aCreateClosesWhenItsListIsHidden() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(.create(listID: "work", due: nil))
        try #require(h.engine.todoPopup != nil)
        h.engine.setTodoListShown("work", false)
        await h.engine.refreshTodosNow()
        #expect(h.engine.todoPopup == nil)
    }

    @Test func aCreateStaysWhenAnotherListIsHidden() async {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(.create(listID: "inbox", due: nil))
        h.engine.setTodoListShown("work", false)
        await h.engine.refreshTodosNow()
        #expect(h.engine.todoPopup == .create(listID: "inbox", due: nil))
    }
}
