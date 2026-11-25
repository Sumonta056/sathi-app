import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
private final class DueBox {
    var hasDate: Bool
    var date: Date
    var minutes: Int?

    init(hasDate: Bool, minutes: Int? = nil) {
        self.hasDate = hasDate
        date = day(2026, 3, 4)
        self.minutes = minutes
    }

    var view: TodoPopupDue {
        TodoPopupDue(
            hasDate: Binding(get: { self.hasDate }, set: { self.hasDate = $0 }),
            date: Binding(get: { self.date }, set: { self.date = $0 }),
            minutes: Binding(get: { self.minutes }, set: { self.minutes = $0 })
        )
    }
}

@MainActor
@Suite("Todo popup due")
struct TodoPopupDueTests {
    private func due(_ box: DueBox) throws -> InspectableView<ViewType.ClassifiedView> {
        try hosted(box.view, EngineHarness()).inspect()
    }

    @Test func noDateShowsOnlyTheDateChip() throws {
        let sut = try due(DueBox(hasDate: false))
        let label = try sut.find(viewWithAccessibilityIdentifier: "todos.edit.date").find(ViewType.Text.self).string()
        #expect([Copywriter.todoNoDate, "+ Date"].contains(label))
        #expect(!PopupFind.has(sut, "todos.popup.addTime"))
        #expect(!PopupFind.has(sut, "todos.popup.removeDate"))
        #expect((try? sut.find(TimeMenu.self)) == nil)
    }

    @Test func aDateShowsTheDateChipAddTimeAndRemove() throws {
        let sut = try due(DueBox(hasDate: true))
        let label = try sut.find(viewWithAccessibilityIdentifier: "todos.edit.date").find(ViewType.Text.self).string()
        #expect(![Copywriter.todoNoDate, "+ Date"].contains(label))
        #expect(PopupFind.has(sut, "todos.popup.addTime"))
        #expect(PopupFind.has(sut, "todos.popup.removeDate"))
        #expect((try? sut.find(TimeMenu.self)) == nil)
    }

    @Test func addTimeSetsTheDefaultTime() throws {
        let box = DueBox(hasDate: true)
        try PopupFind.button(due(box), "todos.popup.addTime").tap()
        #expect(box.minutes == Limits.todoDefaultDueMinutes)
        #expect(box.hasDate)
    }

    @Test func aTimeShowsTheTimeChipInsteadOfAddTime() throws {
        let sut = try due(DueBox(hasDate: true, minutes: 14 * 60))
        #expect(throws: Never.self) { try sut.find(TimeMenu.self) }
        #expect(!PopupFind.has(sut, "todos.popup.addTime"))
        #expect(PopupFind.has(sut, "todos.popup.removeDate"))
    }

    @Test func noTimeKeepsTheDateAndClearsTheTime() throws {
        let box = DueBox(hasDate: true, minutes: 14 * 60)
        try PopupFind.button(due(box), "todos.popup.noTime").tap()
        #expect(box.minutes == nil)
        #expect(box.hasDate)
        #expect(box.date == day(2026, 3, 4))
    }

    @Test func removeClearsTheDateAndTheTime() throws {
        let box = DueBox(hasDate: true, minutes: 14 * 60)
        try PopupFind.button(due(box), "todos.popup.removeDate").tap()
        #expect(!box.hasDate)
        #expect(box.minutes == nil)
    }

    @Test(arguments: [true, false])
    func noTimeChoiceOnlyWithATime(_ hasDate: Bool) throws {
        let sut = try due(DueBox(hasDate: hasDate))
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "todos.edit.date") }
        #expect(!PopupFind.has(sut, "todos.popup.noTime"))
    }
}
