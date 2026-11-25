import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo popup modes")
struct TodoPopupModeTests {
    private let readOnly = TodoPopup.edit(id: "e", fromCalendar: false)

    @Test func aReadOnlyListDisablesTheFields() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, readOnly)
        #expect(try sut.find(viewWithAccessibilityIdentifier: "todos.popup.title").isDisabled())
        #expect(try sut.find(viewWithAccessibilityIdentifier: "todos.popup.notes").isDisabled())
    }

    @Test func aReadOnlyListHasOnlyClose() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, readOnly)
        for id in ["todos.popup.save", "todos.popup.delete", "todos.popup.add", "todos.popup.cancel"] {
            #expect(!PopupFind.has(sut, id))
        }
        #expect(PopupFind.has(sut, "todos.popup.close"))
    }

    @Test func closeClosesAReadOnlyPopup() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.button(PopupFind.card(h, readOnly), "todos.popup.close").tap()
        #expect(h.engine.todoPopup == nil)
        await PopupFind.settle()
        #expect(h.todos.calls.isEmpty)
    }

    @Test func fromTheCalendarShowsMarkDoneAndReminders() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, .edit(id: "a", fromCalendar: true))
        #expect(PopupFind.has(sut, "todos.popup.done"))
        #expect(PopupFind.has(sut, "todos.popup.reminders"))
        #expect(PopupFind.has(sut, "todos.popup.save"))
    }

    @Test func fromThePageHasNoMarkDoneOrReminders() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, .edit(id: "a", fromCalendar: false))
        #expect(PopupFind.has(sut, "todos.popup.save"))
        #expect(!PopupFind.has(sut, "todos.popup.done"))
        #expect(!PopupFind.has(sut, "todos.popup.reminders"))
    }

    @Test func markDoneCompletesTheTodoAndCloses() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.button(PopupFind.card(h, .edit(id: "a", fromCalendar: true)), "todos.popup.done").tap()
        await waitUntil { !h.todos.calls.isEmpty }
        #expect(h.todos.calls == [.doneSet("a", true)])
        await waitUntil { h.engine.todoPopup == nil }
        #expect(h.engine.todoPopup == nil)
    }

    @Test func openInRemindersOpensTheAppAndCloses() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.button(PopupFind.card(h, .edit(id: "a", fromCalendar: true)), "todos.popup.reminders").tap()
        await waitUntil { h.engine.todoPopup == nil }
        #expect(h.links.opened == [URL(fileURLWithPath: "/System/Applications/Reminders.app")])
        #expect(h.engine.todoPopup == nil)
        #expect(h.todos.calls.isEmpty)
    }
}
