import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo popup read-only")
struct TodoPopupReadOnlyTests {
    @Test func fromTheCalendarAReadOnlyTodoOffersRemindersAndClose() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, .edit(id: "e", fromCalendar: true))
        #expect(PopupFind.has(sut, "todos.popup.reminders"))
        #expect(PopupFind.has(sut, "todos.popup.close"))
        for id in ["todos.popup.done", "todos.popup.save", "todos.popup.delete", "todos.popup.cancel"] {
            #expect(!PopupFind.has(sut, id))
        }
    }

    @Test func remindersFromAReadOnlyTodoOpensTheAppAndCloses() async throws {
        let h = await EngineHarness.pageFixture()
        try PopupFind.button(PopupFind.card(h, .edit(id: "e", fromCalendar: true)), "todos.popup.reminders").tap()
        #expect(h.links.opened == [URL(fileURLWithPath: "/System/Applications/Reminders.app")])
        #expect(h.engine.todoPopup == nil)
    }

    @Test func fromThePageAReadOnlyTodoHasNoReminders() async throws {
        let h = await EngineHarness.pageFixture()
        #expect(try !PopupFind.has(PopupFind.card(h, .edit(id: "e", fromCalendar: false)), "todos.popup.reminders"))
    }

    @Test func aReadOnlyTodoShowsItsOwnListSelectedAndDisabled() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, .edit(id: "e", fromCalendar: false))
        let chip = try PopupFind.button(sut, "todos.edit.list.ro")
        #expect(chip.isDisabled())
        #expect(!PopupFind.has(sut, "todos.edit.list.inbox"))
        #expect(!PopupFind.has(sut, "todos.edit.list.work"))
    }

    @Test func theEscButtonIsLabelledClose() throws {
        let sut = try MainDim {}.inspect()
        #expect(try sut.find(ViewType.Button.self).accessibilityLabel().string() == Copywriter.close)
    }
}
