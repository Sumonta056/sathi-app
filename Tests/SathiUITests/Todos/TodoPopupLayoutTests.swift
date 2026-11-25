import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
@testable import ViewInspector

@MainActor
@Suite("Todo popup layout")
struct TodoPopupLayoutTests {
    private let labels = [Copywriter.todoTitleLabel, Copywriter.todoDescriptionLabel, Copywriter.todoDue, Copywriter.todoList]

    private func texts(_ sut: InspectableView<some BaseViewType>) -> [String] {
        sut.findAll(ViewType.Text.self).compactMap { try? $0.string() }
    }

    @Test(arguments: [TodoPopup.create(listID: "inbox", due: nil), .edit(id: "a", fromCalendar: false)])
    func theGroupLabelsComeInOrder(_ popup: TodoPopup) async throws {
        let h = await EngineHarness.pageFixture()
        let all = try texts(PopupFind.card(h, popup))
        let found = labels.compactMap { all.firstIndex(of: $0) }
        #expect(found.count == labels.count)
        #expect(found == found.sorted())
        #expect(all.first == Copywriter.todoTitleLabel)
    }

    @Test func theLabelCopy() {
        #expect(Copywriter.todoTitleLabel == "Title")
        #expect(Copywriter.todoDescriptionLabel == "Description")
        #expect(Copywriter.todoDescriptionPlaceholder == "Add a description")
    }

    @Test(arguments: [TodoPopup.create(listID: "inbox", due: nil), .edit(id: "a", fromCalendar: false)])
    func thePopupHasNoTick(_ popup: TodoPopup) async {
        let h = await EngineHarness.pageFixture()
        #expect((try? PopupFind.card(h, popup).find(TodoTick.self)) == nil)
    }

    @Test func theTitleWithNotesSitInBorderedBoxes() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, .edit(id: "a", fromCalendar: false))
        for id in ["todos.popup.title", "todos.popup.notes"] {
            let field = try sut.find(viewWithAccessibilityIdentifier: id)
            #expect(throws: Never.self) { try field.modifier(TodoPopupFieldBox.self) }
        }
    }

    private func axis(_ field: InspectableView<ViewType.TextField>) throws -> Axis {
        try Inspector.attribute(label: "axis", value: field.content.view, type: Axis.self)
    }

    @Test(arguments: ["todos.popup.title", "todos.popup.notes"])
    func titleWithNotesGrowDownward(_ id: String) async throws {
        let h = await EngineHarness.pageFixture()
        let field = try PopupFind.card(h, .edit(id: "a", fromCalendar: false)).find(viewWithAccessibilityIdentifier: id).textField()
        #expect(try axis(field) == .vertical)
        #expect(!field.modifiersMatching { $0.modifierType.contains("LineLimit") }.isEmpty)
    }

    @Test func aTitleStaysOneParagraph() {
        #expect(TodoPopupCard.oneLine("Buy\nmilk") == "Buymilk")
        #expect(TodoPopupCard.oneLine("Buy milk\r\n") == "Buy milk")
        #expect(TodoPopupCard.oneLine("Buy milk") == "Buy milk")
    }

    @Test func aNewLineTypedInTheTitleIsDropped() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.openTodoPopup(.edit(id: "a", fromCalendar: false))
        let title = try hosted(TodoPopupHost(), h).inspect().find(viewWithAccessibilityIdentifier: "todos.popup.title").textField()
        try title.setInput("Alpha\n")
        #expect(!h.engine.todoPopupChanged)
    }

    @Test func theNotesFieldIsMultiLineWithAPlaceholder() async throws {
        let h = await EngineHarness.pageFixture()
        let notes = try PopupFind.card(h, .create(listID: "inbox", due: nil))
            .find(viewWithAccessibilityIdentifier: "todos.popup.notes").textField()
        #expect(try notes.labelView().text().string() == Copywriter.todoDescriptionPlaceholder)
        #expect(String(describing: type(of: notes.content.view)).contains("TextField"))
        #expect(!notes.modifiersMatching { $0.modifierType.contains("LineLimit") }.isEmpty)
        #expect(UIMetrics.todoPopupNotesLines == 3)
    }

    @Test func theListChipsWrapInsteadOfScrolling() async throws {
        let h = await EngineHarness.pageFixture()
        let chips = TodoEditListChips(lists: h.engine.todoOrderedLists, selection: .constant("inbox"))
        let sut = try hosted(chips, h).inspect()
        #expect((try? sut.find(ViewType.ScrollView.self)) == nil)
        #expect(PopupFind.has(sut, "todos.edit.list.inbox"))
        #expect(PopupFind.has(sut, "todos.edit.list.work"))
    }

    @Test func theContentHasTopRoom() {
        #expect(UIMetrics.todoPopupContentTop > 0)
    }
}
