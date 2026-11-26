import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("EngineTodoTagColor")
struct EngineTodoTagColorTests {
    private let green = "#34C759"
    private let red = "#FF3B30"
    private let blue = "#007AFF"
    private let grey = "#8E8E93"

    private func tagged(_ tags: [String: [String]], colors: [String: String] = [:]) async -> EngineHarness {
        let lists = [makeTodoList("inbox", "Inbox"), makeTodoList("work", "Work"), makeReadOnlyTodoList("ro")]
        return await EngineHarness.todosReady(lists: lists, items: EngineHarness.pageItems) {
            $0.prefs.todos.tags = tags
            $0.prefs.todos.tagColors = colors
        }
    }

    @Test func theColorPickedAtCreateIsKept() async {
        let h = await EngineHarness.pageFixture()
        h.engine.setTodoTags("a", ["work"], colors: ["work": green])
        #expect(h.engine.todoTagColor("work") == green)
        #expect(h.engine.todoTagColor("WORK") == green)
        #expect(h.engine.data.prefs.todos.tagColors == ["work": green])
        #expect(h.store.prefs.todos.tagColors == ["work": green])
    }

    @Test func theColorIsKeyedByTheLowerCaseCleanName() async {
        let h = await EngineHarness.pageFixture()
        h.engine.setTodoTags("a", ["Deep Work"], colors: ["deep-work": blue])
        #expect(h.engine.todoTagColor("Deep-Work") == blue)
        #expect(h.engine.data.prefs.todos.tagColors == ["deep-work": blue])
    }

    @Test func theColorIsReusedOnAnotherTodo() async {
        let h = await EngineHarness.pageFixture()
        h.engine.setTodoTags("a", ["work"], colors: ["work": green])
        h.engine.setTodoTags("c", ["work"])
        #expect(h.engine.todoTags("c").map(TodoTags.key) == ["work"])
        #expect(h.engine.todoTagColor("work") == green)
        #expect(h.engine.data.prefs.todos.tagColors == ["work": green])
    }

    @Test func anExistingTagKeepsItsColorWhenAddedWithAnother() async {
        let h = await tagged(["a": ["work"]], colors: ["work": green])
        h.engine.setTodoTags("c", ["Work"], colors: ["work": red])
        #expect(h.engine.todoTagColor("work") == green)
    }

    @Test func aNonPaletteColorAtCreateIsNotSaved() async {
        let h = await EngineHarness.pageFixture()
        h.engine.setTodoTags("a", ["work"], colors: ["work": "#123456"])
        #expect(h.engine.data.prefs.todos.tagColors["work"] == nil)
        #expect(h.engine.todoTagColor("work") == grey)
    }

    @Test func aTagWithNoColorIsGrey() async {
        let h = await tagged(["a": ["work"]])
        #expect(h.engine.todoTagColor("work") == grey)
    }

    @Test func aSavedColorOutsideThePaletteShowsGrey() async {
        let h = await tagged(["a": ["work"]], colors: ["work": "#ABCDEF"])
        #expect(h.engine.todoTagColor("work") == grey)
    }

    @Test func setTodoTagColorChangesItForEveryTodo() async {
        let h = await tagged(["a": ["work"], "c": ["Work"]], colors: ["work": green])
        h.engine.setTodoTagColor("Work", blue)
        #expect(h.engine.todoTagColor("work") == blue)
        #expect(h.engine.data.prefs.todos.tagColors == ["work": blue])
        #expect(h.store.prefs.todos.tagColors == ["work": blue])
    }

    @Test func setTodoTagColorGivesAColorToATagWithNone() async {
        let h = await tagged(["a": ["work"]])
        h.engine.setTodoTagColor("work", red)
        #expect(h.engine.todoTagColor("work") == red)
    }

    @Test func setTodoTagColorIgnoresANonPaletteHex() async {
        let h = await tagged(["a": ["work"]], colors: ["work": green])
        h.engine.setTodoTagColor("work", "#123456")
        #expect(h.engine.data.prefs.todos.tagColors == ["work": green])
    }

    @Test func setTodoTagColorIgnoresAnUnknownTag() async {
        let h = await tagged(["a": ["work"]], colors: ["work": green])
        h.engine.setTodoTagColor("nope", blue)
        #expect(h.engine.data.prefs.todos.tagColors == ["work": green])
    }

    @Test func aTagNoTodoUsesLosesItsColor() async {
        let h = await tagged(["a": ["work"], "c": ["home"]], colors: ["work": green, "home": red])
        h.engine.setTodoTags("c", [])
        #expect(h.engine.data.prefs.todos.tagColors == ["work": green])
        #expect(h.store.prefs.todos.tagColors == ["work": green])
    }

    @Test func aTagStillUsedElsewhereKeepsItsColor() async {
        let h = await tagged(["a": ["work"], "c": ["work"]], colors: ["work": green])
        h.engine.setTodoTags("a", [])
        #expect(h.engine.data.prefs.todos.tagColors == ["work": green])
    }

    @Test func stalePreExistingColorsArePrunedOnTheNextSet() async {
        let h = await tagged(["a": ["work"]], colors: ["work": green, "old": red])
        h.engine.setTodoTags("c", ["home"], colors: ["home": blue])
        #expect(h.engine.data.prefs.todos.tagColors == ["work": green, "home": blue])
    }

    @Test func anEditWithANewTagSavesItsColor() async throws {
        let h = await EngineHarness.pageFixture()
        let todo = try #require(h.engine.todoSnapshot.todos.first { $0.id == "a" })
        var form = TodoEditForm(todo: todo, calendar: .current, tags: [])
        form.tags = ["work"]
        form.newTagColors = ["work": blue]
        _ = await h.engine.saveTodo(todo, form)
        #expect(h.engine.todoTagColor("work") == blue)
    }

    @Test func anAddWithANewTagSavesItsColor() async {
        let h = await EngineHarness.pageFixture()
        h.todos.nextResult = .done(id: "n")
        var form = TodoEditForm(listID: "inbox", due: nil, today: day(2026, 3, 4, 10), calendar: .current)
        form.title = "Buy milk"
        form.tags = ["shop"]
        form.newTagColors = ["shop": red]
        _ = await h.engine.addTodo(form)
        #expect(h.engine.todoTagColor("shop") == red)
    }

    @Test func copy() {
        #expect(Copywriter.todoTagsLabel == "Tags")
        #expect(Copywriter.todoNewTag == "+ New tag")
        #expect(Copywriter.todoTagMore(2) == "+2")
    }
}
