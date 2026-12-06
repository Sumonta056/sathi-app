import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo row tags")
struct TodoRowTagTests {
    private let five = ["one", "two", "three", "four", "five"]

    private func ready(_ tags: [String]) async -> EngineHarness {
        await EngineHarness.todosReady(lists: [makeTodoList("inbox", "Inbox")], items: [makeTodo("a", "Plan trip")]) {
            $0.prefs.todos.tags = ["a": tags]
        }
    }

    private func row(
        _ h: EngineHarness,
        below: Bool = false,
        layout: MainLayout = NarrowSupport.wide
    ) throws -> InspectableView<ViewType.ClassifiedView> {
        let view = TodoRow(todo: makeTodo("a", "Plan trip"), canEdit: true, metaBelow: below, onSelect: {})
        return try hosted(view.environment(\.mainLayout, layout), h).inspect()
    }

    private func has(_ sut: InspectableView<some BaseViewType>, _ id: String) -> Bool {
        (try? sut.find(viewWithAccessibilityIdentifier: id)) != nil
    }

    private func shown(_ sut: InspectableView<some BaseViewType>, _ tags: [String]) -> [String] {
        tags.filter { has(sut, "todos.row.tag.a.\($0)") }
    }

    private func more(_ sut: InspectableView<some BaseViewType>) throws -> String {
        let view = try sut.find(viewWithAccessibilityIdentifier: "todos.row.tags.more.a")
        if let s = try? view.text().string() { return s }
        return try view.find(ViewType.Text.self).string()
    }

    @Test func aWideListRowShowsEveryTagUpToThree() async throws {
        let h = await ready(["work", "home"])
        let sut = try row(h)
        #expect(shown(sut, ["work", "home"]) == ["work", "home"])
        #expect(!has(sut, "todos.row.tags.more.a"))
    }

    @Test func aPillShowsTheTagName() async throws {
        let h = await ready(["work"])
        let pill = try row(h).find(viewWithAccessibilityIdentifier: "todos.row.tag.a.work")
        #expect(throws: Never.self) { try pill.find(text: "work") }
    }

    @Test func aWideListRowShowsThreeThenMore() async throws {
        let h = await ready(five)
        let sut = try row(h)
        #expect(shown(sut, five) == ["one", "two", "three"])
        #expect(try more(sut) == "+2")
    }

    @Test func aNarrowListRowShowsOneThenMore() async throws {
        let h = await ready(["work", "home", "gym"])
        let sut = try row(h, layout: NarrowSupport.narrow)
        #expect(shown(sut, ["work", "home", "gym"]) == ["work"])
        #expect(try more(sut) == "+2")
    }

    @Test func aBoardRowShowsOneThenMore() async throws {
        let h = await ready(five)
        let sut = try row(h, below: true)
        #expect(shown(sut, five) == ["one"])
        #expect(try more(sut) == "+4")
    }

    @Test func theTagsSitOnTheTitleLineOfABoardRow() async throws {
        let h = await ready(["work"])
        let sut = try row(h, below: true)
        let line = try sut.find(viewWithAccessibilityIdentifier: "todos.row.titleline.a")
        #expect(has(line, "todos.row.tag.a.work"))
        #expect(has(line, "todos.row.title.a"))
        #expect(!has(sut, "todos.row.meta.below.a"))
    }

    @Test func aBoardRowWithOnlyTagsHasNoBelowLine() async throws {
        let h = await ready(["work"])
        #expect(try !has(row(h, below: true), "todos.row.meta.below.a"))
    }

    @Test func aRowWithNoTagsShowsNoPills() async throws {
        let h = await ready([])
        let sut = try row(h)
        #expect(!has(sut, "todos.row.tags.more.a"))
        #expect(try !has(row(h, below: true), "todos.row.meta.below.a"))
    }

    @Test func aRowOfAnotherTodoShowsOnlyItsOwnTags() async throws {
        let h = await EngineHarness.todosReady(lists: [makeTodoList("inbox", "Inbox")], items: [makeTodo("a"), makeTodo("b")]) {
            $0.prefs.todos.tags = ["b": ["work"]]
        }
        let sut = try row(h)
        #expect(!has(sut, "todos.row.tag.a.work"))
        #expect(!has(sut, "todos.row.tag.b.work"))
    }

    @Test func aBoardCardShowsTheTagsOfItsRows() async throws {
        let h = await EngineHarness.todosReady(lists: [makeTodoList("inbox", "Inbox")], items: [makeTodo("a", "Plan trip")]) {
            $0.prefs.todos.allView = .board
            $0.prefs.todos.tags = ["a": ["work"]]
        }
        let sut = try hosted(TodoItemsColumn(selection: .smart(.all)), h).inspect()
        let card = try sut.find(viewWithAccessibilityIdentifier: "todos.board.card.inbox")
        #expect(has(card, "todos.row.tag.a.work"))
    }
}
