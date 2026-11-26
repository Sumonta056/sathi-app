import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("EngineTodoTags")
struct EngineTodoTagsTests {
    private func tagged(_ tags: [String: [String]], colors: [String: String] = [:]) async -> EngineHarness {
        let lists = [makeTodoList("inbox", "Inbox"), makeTodoList("work", "Work"), makeReadOnlyTodoList("ro")]
        return await EngineHarness.todosReady(lists: lists, items: EngineHarness.pageItems) {
            $0.prefs.todos.tags = tags
            $0.prefs.todos.tagColors = colors
        }
    }

    private func editForm(_ h: EngineHarness, _ id: String) throws -> (Todo, TodoEditForm) {
        let todo = try #require(h.engine.todoSnapshot.todos.first { $0.id == id })
        return (todo, TodoEditForm(todo: todo, calendar: .current, tags: h.engine.todoTags(id)))
    }

    private func createForm(_ title: String, tags: [String]) -> TodoEditForm {
        var f = TodoEditForm(listID: "inbox", due: nil, today: day(2026, 3, 4, 10), calendar: .current)
        f.title = title
        f.tags = tags
        return f
    }

    @Test func todoTagsReadsTheSavedTags() async {
        let h = await tagged(["a": ["work", "home"]])
        #expect(h.engine.todoTags("a") == ["work", "home"])
        #expect(h.engine.todoTags("c").isEmpty)
    }

    @Test func setTodoTagsCleansAndDedupes() async {
        let h = await EngineHarness.pageFixture()
        h.engine.setTodoTags("a", [" #deep work", "Home", "home", "  "])
        #expect(h.engine.todoTags("a") == ["deep-work", "Home"])
    }

    @Test func tagsAreSavedInThePrefs() async {
        let h = await EngineHarness.pageFixture()
        h.engine.setTodoTags("a", ["work"])
        #expect(h.engine.data.prefs.todos.tags == ["a": ["work"]])
        #expect(h.store.prefs.todos.tags == ["a": ["work"]])
    }

    @Test func anEmptyListRemovesTheKey() async {
        let h = await tagged(["a": ["work"], "c": ["home"]])
        h.engine.setTodoTags("a", [])
        #expect(h.engine.data.prefs.todos.tags == ["c": ["home"]])
    }

    @Test func allTodoTagsIsUniqueAndAToZ() async {
        let h = await tagged(["a": ["zed", "Work"], "c": ["work", "alpha"], "f": ["Beta"]])
        let all = h.engine.allTodoTags
        #expect(all.map(TodoTags.key) == ["alpha", "beta", "work", "zed"])
    }

    @Test func saveOfAnEditSavesTheTags() async throws {
        let h = await tagged(["a": ["work"]])
        var (todo, form) = try editForm(h, "a")
        form.tags = ["work", "home"]
        #expect(await h.engine.saveTodo(todo, form) == .saved)
        #expect(h.engine.todoTags("a") == ["work", "home"])
        #expect(h.store.prefs.todos.tags["a"] == ["work", "home"])
    }

    @Test func saveCanRemoveEveryTag() async throws {
        let h = await tagged(["a": ["work"], "c": ["home"]])
        var (todo, form) = try editForm(h, "a")
        form.tags = []
        _ = await h.engine.saveTodo(todo, form)
        #expect(h.engine.data.prefs.todos.tags == ["c": ["home"]])
    }

    @Test func aFailedSaveSavesNoTags() async throws {
        let h = await tagged(["a": ["work"]])
        h.todos.nextResult = .failed
        var (todo, form) = try editForm(h, "a")
        form.title = "Renamed"
        form.tags = ["home"]
        #expect(await h.engine.saveTodo(todo, form) == .failed)
        #expect(h.engine.todoTags("a") == ["work"])
    }

    @Test func aPartlySavedEditStillSavesTheTags() async throws {
        let h = await EngineHarness.pageFixture()
        h.todos.moveResult = .failed
        var (todo, form) = try editForm(h, "a")
        form.listID = "work"
        form.tags = ["home"]
        #expect(await h.engine.saveTodo(todo, form) == .partlySaved)
        #expect(h.engine.todoTags("a") == ["home"])
    }

    @Test func addSavesTheTagsForTheNewID() async {
        let h = await EngineHarness.pageFixture()
        h.todos.nextResult = .done(id: "n")
        let r = await h.engine.addTodo(createForm("Buy milk", tags: ["shop"]))
        #expect(r == .done(id: "n"))
        #expect(h.todos.calls == [.added(TodoDraft(listID: "inbox", title: "Buy milk", notes: "", due: nil))])
        #expect(h.engine.todoTags("n") == ["shop"])
        #expect(h.store.prefs.todos.tags["n"] == ["shop"])
    }

    @Test func aFailedAddSavesNoTags() async {
        let h = await EngineHarness.pageFixture()
        h.todos.nextResult = .failed
        #expect(await h.engine.addTodo(createForm("Buy milk", tags: ["shop"])) == .failed)
        #expect(h.engine.data.prefs.todos.tags.isEmpty)
        #expect(h.engine.allTodoTags.isEmpty)
    }

    @Test func anAddWithABlankTitleWritesNothing() async {
        let h = await EngineHarness.pageFixture()
        #expect(await h.engine.addTodo(createForm("  ", tags: ["shop"])) == .failed)
        #expect(h.todos.calls.isEmpty)
        #expect(h.engine.data.prefs.todos.tags.isEmpty)
    }

    @Test func deleteRemovesTheTagsAndUnusedColors() async {
        let h = await tagged(["a": ["work", "solo"], "c": ["work"]], colors: ["work": "#34C759", "solo": "#FF9500"])
        h.todos.nextResult = .done(id: "a")
        #expect(await h.engine.deleteTodo("a") == .done(id: "a"))
        #expect(h.engine.data.prefs.todos.tags == ["c": ["work"]])
        #expect(h.engine.data.prefs.todos.tagColors == ["work": "#34C759"])
        #expect(h.store.prefs.todos.tags["a"] == nil)
    }

    @Test func anEditPopupStartsWithTheTodosTags() async {
        let h = await tagged(["a": ["work", "home"]])
        h.engine.openTodoPopup(.edit(id: "a", fromCalendar: false))
        #expect(h.engine.todoPopupStart?.tags == ["work", "home"])
    }

    @Test func aCreatePopupStartsWithNoTags() async {
        let h = await tagged(["a": ["work"]])
        h.engine.openTodoPopup(.create(listID: "inbox", due: nil))
        #expect(h.engine.todoPopupStart?.tags == [])
    }

    @Test func aFailedDeleteKeepsTheTags() async {
        let h = await tagged(["a": ["work"]], colors: ["work": "#34C759"])
        h.todos.nextResult = .failed
        _ = await h.engine.deleteTodo("a")
        #expect(h.engine.todoTags("a") == ["work"])
        #expect(h.engine.data.prefs.todos.tagColors == ["work": "#34C759"])
    }
}
