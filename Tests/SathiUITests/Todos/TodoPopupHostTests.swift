import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo popup host")
struct TodoPopupHostTests {
    private func host(_ h: EngineHarness, changed: Bool = false) throws -> InspectableView<ViewType.ClassifiedView> {
        if changed { h.engine.setTodoPopupChanged(true) }
        return try hosted(TodoPopupHost(), h).inspect()
    }

    @Test func showsNothingWithNoPopup() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try host(h)
        #expect((try? sut.find(TodoPopupCard.self)) == nil)
        #expect((try? sut.find(MainDim.self)) == nil)
        #expect(!PopupFind.has(sut, "todos.popup.scrim"))
    }

    @Test func showsTheScrimAndTheCardWhenOpen() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(.create(listID: "inbox", due: nil))
        let sut = try host(h)
        #expect(throws: Never.self) { try sut.find(MainDim.self) }
        #expect(PopupFind.has(sut, "todos.popup.scrim"))
        #expect(try sut.find(TodoPopupCard.self).actualView().popup == .create(listID: "inbox", due: nil))
    }

    @Test func resolvesTheTodoForAnEdit() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(.edit(id: "b", fromCalendar: false))
        let card = try host(h).find(TodoPopupCard.self)
        #expect(try card.actualView().todo?.id == "b")
        #expect(try card.find(viewWithAccessibilityIdentifier: "todos.popup.title").textField().input() == "Bravo")
    }

    @Test func aScrimTapClosesAnUnchangedPopup() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(.edit(id: "a", fromCalendar: false))
        try host(h).find(MainDim.self).find(ViewType.Color.self).callOnTapGesture()
        #expect(h.engine.todoPopup == nil)
    }

    @Test func aScrimTapDoesNothingAfterAChange() async throws {
        let h = await EngineHarness.pageFixture()
        let open = TodoPopup.edit(id: "a", fromCalendar: false)
        h.engine.openTodoPopup(open)
        let dim = try host(h, changed: true).find(MainDim.self)
        try dim.find(ViewType.Color.self).callOnTapGesture()
        #expect(h.engine.todoPopup == open)
    }

    @Test func escStillCancelsAChangedPopup() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(.edit(id: "a", fromCalendar: false))
        try host(h, changed: true).find(MainDim.self).find(ViewType.Button.self).tap()
        #expect(h.engine.todoPopup == nil)
        #expect(h.todos.calls.isEmpty)
    }

    @Test func aDimThatDoesNotCloseOnTapStillClosesOnEsc() throws {
        var closed = 0
        let sut = try MainDim(tapCloses: false) { closed += 1 }.inspect()
        try? sut.find(ViewType.Color.self).callOnTapGesture()
        #expect(closed == 0)
        try sut.find(ViewType.Button.self).tap()
        #expect(closed == 1)
    }

    @Test func aDimClosesOnTapByDefault() throws {
        var closed = 0
        try MainDim { closed += 1 }.inspect().find(ViewType.Color.self).callOnTapGesture()
        #expect(closed == 1)
    }

    @Test func mainViewShowsThePopupOnlyWhenOpen() async throws {
        let h = await EngineHarness.pageFixture()
        let closedView = try MainView(route: MainRoute(.todos)).environmentObject(h.engine).inspect()
        #expect((try? closedView.find(TodoPopupCard.self)) == nil)
        h.engine.openTodoPopup(.edit(id: "a", fromCalendar: false))
        let open = try MainView(route: MainRoute(.todos)).environmentObject(h.engine).inspect()
        #expect(try open.find(TodoPopupCard.self).actualView().todo?.id == "a")
    }
}
