import Combine
import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("EngineTodoPopupWrite")
struct EngineTodoPopupWriteTests {
    private let a = TodoPopup.edit(id: "a", fromCalendar: false)
    private let b = TodoPopup.edit(id: "b", fromCalendar: false)

    @Test func aSecondWriteWaitsForTheFirst() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(a)
        let first = try #require(h.engine.beginTodoPopupWrite())
        #expect(h.engine.todoPopupSaving)
        #expect(h.engine.beginTodoPopupWrite() == nil)
        h.engine.finishTodoPopupWrite(first, close: false)
        #expect(!h.engine.todoPopupSaving)
        #expect(h.engine.todoPopup == a)
        #expect(h.engine.beginTodoPopupWrite() != nil)
    }

    @Test func aClosingFinishSkipsTheSavingWrite() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(a)
        let s = try #require(h.engine.beginTodoPopupWrite())
        var sends = 0
        let sub = h.engine.objectWillChange.sink { sends += 1 }
        h.engine.finishTodoPopupWrite(s, close: true)
        sub.cancel()
        #expect(sends == 2)
        #expect(h.engine.todoPopup == nil)
        #expect(!h.engine.todoPopupSaving)
    }

    @Test func noWriteWithNoPopup() async {
        let h = await EngineHarness.pageFixture()
        #expect(h.engine.beginTodoPopupWrite() == nil)
    }

    @Test func aFinishedWriteCanClose() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(a)
        let s = try #require(h.engine.beginTodoPopupWrite())
        h.engine.finishTodoPopupWrite(s, close: true)
        #expect(h.engine.todoPopup == nil)
        #expect(!h.engine.todoPopupSaving)
    }

    @Test(arguments: [false, true])
    func aLateFinishNeverTouchesALaterPopup(_ samePopup: Bool) async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(a)
        let late = try #require(h.engine.beginTodoPopupWrite())
        h.engine.closeTodoPopup()
        let next = samePopup ? a : b
        h.engine.openTodoPopup(next)
        #expect(!h.engine.todoPopupSaving)
        #expect(!h.engine.isTodoPopupSession(late))
        h.engine.finishTodoPopupWrite(late, close: true)
        #expect(h.engine.todoPopup == next)
    }

    @Test func changedIsSetAndResetWhenANewPopupOpens() async {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(a)
        h.engine.setTodoPopupChanged(true)
        #expect(h.engine.todoPopupChanged)
        h.engine.closeTodoPopup()
        #expect(!h.engine.todoPopupChanged)
        h.engine.openTodoPopup(b)
        #expect(!h.engine.todoPopupChanged)
    }

    @Test func changeFlagNeedsAnOpenPopup() async {
        let h = await EngineHarness.pageFixture()
        h.engine.setTodoPopupChanged(true)
        #expect(!h.engine.todoPopupChanged)
    }

    @Test func theStartFormIsTakenOnceAtOpen() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(a)
        #expect(h.engine.todoPopupStart?.title == "Alpha")
        h.todos.todosValue = h.todos.todosValue.map { t in
            var t = t
            if t.id == "a" { t.title = "Changed elsewhere" }
            return t
        }
        h.todos.revision += 1
        await h.engine.refreshTodosNow()
        try #require(h.engine.todoSnapshot.todos.first { $0.id == "a" }?.title == "Changed elsewhere")
        #expect(h.engine.todoPopupStart?.title == "Alpha")
    }

    @Test func theCreateStartUsesThePopupListAndDue() async {
        let h = await EngineHarness.pageFixture()
        let due = TodoDue(date: day(2026, 3, 4), hasTime: false)
        h.engine.openTodoPopup(.create(listID: "work", due: due))
        #expect(h.engine.todoPopupStart?.listID == "work")
        #expect(h.engine.todoPopupStart?.hasDate == true)
        #expect(h.engine.todoPopupStart?.title == "")
    }

    @Test func closingClearsTheStart() async {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(a)
        h.engine.closeTodoPopup()
        #expect(h.engine.todoPopupStart == nil)
    }
}
