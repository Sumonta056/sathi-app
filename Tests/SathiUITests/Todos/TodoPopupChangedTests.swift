import AppKit
import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
@testable import ViewInspector

@MainActor
@Suite("Todo popup changed and lifecycle")
struct TodoPopupChangedTests {
    private let editA = TodoPopup.edit(id: "a", fromCalendar: false)

    private func host(_ h: EngineHarness) throws -> InspectableView<ViewType.ClassifiedView> {
        try hosted(TodoPopupHost(), h).inspect()
    }

    private func tapScrim(_ h: EngineHarness) throws {
        try host(h).find(MainDim.self).find(ViewType.Color.self).callOnTapGesture()
    }

    @Test func typingInTheTitleStopsTheScrimClosing() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(editA)
        try host(h).find(viewWithAccessibilityIdentifier: "todos.popup.title").textField().setInput("Alpha 2")
        #expect(h.engine.todoPopupChanged)
        try tapScrim(h)
        #expect(h.engine.todoPopup == editA)
    }

    @Test func typingBackTheOldTitleLetsTheScrimCloseAgain() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(editA)
        let field = try host(h).find(viewWithAccessibilityIdentifier: "todos.popup.title").textField()
        try field.setInput("Alpha 2")
        try field.setInput("Alpha")
        #expect(!h.engine.todoPopupChanged)
        try tapScrim(h)
        #expect(h.engine.todoPopup == nil)
    }

    @Test func aNewPopupStartsUnchanged() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(editA)
        try host(h).find(viewWithAccessibilityIdentifier: "todos.popup.notes").textField().setInput("More")
        h.engine.closeTodoPopup()
        h.engine.openTodoPopup(.edit(id: "b", fromCalendar: false))
        #expect(!h.engine.todoPopupChanged)
        try tapScrim(h)
        #expect(h.engine.todoPopup == nil)
    }

    @Test func anOutsideTitleChangeKeepsTheOpenedTitleAndCountsAsUnchanged() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(editA)
        h.todos.todosValue = h.todos.todosValue.map { t in
            var t = t
            if t.id == "a" { t.title = "Changed elsewhere" }
            return t
        }
        h.todos.revision += 1
        await h.engine.refreshTodosNow()
        try #require(h.engine.todoSnapshot.todos.first { $0.id == "a" }?.title == "Changed elsewhere")
        let sut = try host(h)
        #expect(try sut.find(viewWithAccessibilityIdentifier: "todos.popup.title").textField().input() == "Alpha")
        #expect(!h.engine.todoPopupChanged)
        try tapScrim(h)
        #expect(h.engine.todoPopup == nil)
    }

    @Test func aPageChangeClosesThePopup() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(editA)
        let sut = try MainView(route: MainRoute(.todos)).environmentObject(h.engine).inspect()
        try sut.find(ViewType.HStack.self).callOnChange(newValue: MainPage.dashboard(.day), index: 0)
        #expect(h.engine.todoPopup == nil)
    }

    @Test func closingTheMainWindowClosesThePopup() async {
        let h = await EngineHarness.pageFixture()
        let c = UIController()
        c.engine = h.engine
        c.mainWindowClosed = {}
        h.engine.openTodoPopup(editA)
        c.mainWillClose()
        #expect(h.engine.todoPopup == nil)
    }

    @Test func theTitleTakesFocusOnlyWhenEditable() {
        #expect(TodoPopupCard.focusesTitle(canEdit: true))
        #expect(!TodoPopupCard.focusesTitle(canEdit: false))
    }

    @Test func theTitleFieldHasAFocusBinding() async throws {
        let h = await EngineHarness.pageFixture()
        let title = try PopupFind.card(h, editA).find(viewWithAccessibilityIdentifier: "todos.popup.title")
        #expect(!title.modifiersMatching { $0.modifierType.contains("FocusedModifier") || $0.modifierType.contains("Focus") }.isEmpty)
    }

    @Test func theScrollStartsCappedBeforeItMeasures() {
        #expect(TodoPopupScroll.height(measured: 0, max: 300) == 300)
        #expect(TodoPopupScroll.height(measured: 120, max: 300) == 120)
        #expect(TodoPopupScroll.height(measured: 500, max: 300) == 300)
        #expect(TodoPopupScroll.height(measured: 0, max: .infinity) == nil)
    }
}
