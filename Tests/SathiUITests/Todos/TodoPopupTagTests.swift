import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo popup tags")
struct TodoPopupTagTests {
    private let editA = TodoPopup.edit(id: "a", fromCalendar: false)
    private let create = TodoPopup.create(listID: "inbox", due: nil)

    private func ready() async -> EngineHarness {
        let lists = [makeTodoList("inbox", "Inbox"), makeTodoList("work", "Work"), makeReadOnlyTodoList("ro")]
        return await EngineHarness.todosReady(lists: lists, items: EngineHarness.pageItems) {
            $0.prefs.todos.tags = ["a": ["work"], "c": ["home"], "e": ["shared"]]
            $0.prefs.todos.tagColors = ["work": "#34C759"]
        }
    }

    private func texts(_ sut: InspectableView<some BaseViewType>) -> [String] {
        sut.findAll(ViewType.Text.self).compactMap { try? $0.string() }
    }

    @Test func theTagsGroupComesAfterList() async throws {
        let h = await ready()
        let all = try texts(PopupFind.card(h, editA))
        let list = try #require(all.firstIndex(of: Copywriter.todoList))
        let tags = try #require(all.firstIndex(of: Copywriter.todoTagsLabel))
        #expect(list < tags)
    }

    @Test func everyExistingTagIsAChip() async throws {
        let h = await ready()
        let sut = try PopupFind.card(h, editA)
        for name in ["work", "home", "shared"] {
            #expect(PopupFind.has(sut, "todos.edit.tag.\(name)"))
        }
        #expect(PopupFind.has(sut, "todos.edit.tag.new"))
    }

    @Test func theNewChipSaysNewTag() async throws {
        let h = await ready()
        let chip = try PopupFind.card(h, editA).find(viewWithAccessibilityIdentifier: "todos.edit.tag.new")
        #expect(throws: Never.self) { try chip.find(text: Copywriter.todoNewTag) }
    }

    @Test func theTodosOwnTagIsSelected() async throws {
        let h = await ready()
        let sut = try PopupFind.card(h, editA)
        #expect(try A11y.isSelected(PopupFind.button(sut, "todos.edit.tag.work")))
        #expect(try !A11y.isSelected(PopupFind.button(sut, "todos.edit.tag.home")))
    }

    @Test func aCreatePopupHasNoTagSelected() async throws {
        let h = await ready()
        let sut = try PopupFind.card(h, create)
        #expect(try !A11y.isSelected(PopupFind.button(sut, "todos.edit.tag.work")))
        #expect(try !A11y.isSelected(PopupFind.button(sut, "todos.edit.tag.home")))
    }

    @Test func tappingAnOffChipIsAChange() async throws {
        let h = await ready()
        try PopupFind.button(PopupFind.card(h, editA), "todos.edit.tag.home").tap()
        #expect(h.engine.todoPopupChanged)
    }

    @Test func tappingAnOnChipIsAChange() async throws {
        let h = await ready()
        try PopupFind.button(PopupFind.card(h, editA), "todos.edit.tag.work").tap()
        #expect(h.engine.todoPopupChanged)
    }

    @Test func aFormTagShowsSelected() async throws {
        let h = await ready()
        let todo = PopupFind.todo(h, "a")
        let form = TodoEditForm(todo: todo, calendar: h.engine.calendar, tags: ["work", "home"])
        let sut = try PopupFind.card(h, editA, form: form)
        #expect(try A11y.isSelected(PopupFind.button(sut, "todos.edit.tag.home")))
    }

    @Test func saveWritesTheFormTags() async throws {
        let h = await ready()
        let todo = PopupFind.todo(h, "a")
        let form = TodoEditForm(todo: todo, calendar: h.engine.calendar, tags: ["work", "home"])
        try PopupFind.button(PopupFind.card(h, editA, form: form), "todos.popup.save").tap()
        await waitUntil { h.engine.todoTags("a") == ["work", "home"] }
        #expect(h.engine.todoTags("a") == ["work", "home"])
    }

    @Test func addWritesTheTagsForTheNewTodo() async throws {
        let h = await ready()
        h.todos.nextResult = .done(id: "n")
        var form = TodoEditForm(listID: "inbox", due: nil, today: h.engine.now, calendar: h.engine.calendar)
        form.title = "Buy milk"
        form.tags = ["home"]
        try PopupFind.button(PopupFind.card(h, create, form: form), "todos.popup.add").tap()
        await waitUntil { !h.engine.todoTags("n").isEmpty }
        #expect(h.engine.todoTags("n") == ["home"])
    }

    @Test func aReadOnlyListShowsTheChipsOff() async throws {
        let h = await ready()
        let sut = try PopupFind.card(h, .edit(id: "e", fromCalendar: false))
        #expect(try PopupFind.button(sut, "todos.edit.tag.shared").isDisabled())
    }
}
