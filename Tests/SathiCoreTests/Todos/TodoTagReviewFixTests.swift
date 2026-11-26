import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("TodoTagReviewFix")
struct TodoTagReviewFixTests {
    private func editForm(_ h: EngineHarness, _ id: String) throws -> (Todo, TodoEditForm) {
        let todo = try #require(h.engine.todoSnapshot.todos.first { $0.id == id })
        return (todo, TodoEditForm(todo: todo, calendar: .current, tags: h.engine.todoTags(id)))
    }

    @Test func aMoveThatGivesANewIDSavesTheTagsUnderTheNewID() async throws {
        let h = await EngineHarness.pageFixture()
        h.engine.setTodoTags("a", ["work"])
        h.todos.moveResult = .done(id: "m")
        var (todo, form) = try editForm(h, "a")
        form.listID = "work"
        form.tags = ["home"]
        #expect(await h.engine.saveTodo(todo, form) == .saved)
        #expect(h.engine.todoTags("m") == ["home"])
        #expect(h.engine.todoTags("a").isEmpty)
    }

    @Test func aTagsOnlySaveWritesNothingToReminders() async throws {
        let h = await EngineHarness.pageFixture()
        let before = h.todos.calls.count
        var (todo, form) = try editForm(h, "a")
        form.tags = ["home"]
        #expect(await h.engine.saveTodo(todo, form) == .saved)
        #expect(h.todos.calls.count == before)
        #expect(h.engine.todoTags("a") == ["home"])
    }

    @Test func oneBadTagEntryKeepsTheOthers() throws {
        let json = ##"{"todos":{"tags":{"a":["work"],"b":5},"tagColors":{"work":"#34C759","x":3}}}"##
        let p = try JSONDecoder().decode(Prefs.self, from: Data(json.utf8))
        #expect(p.todos.tags == ["a": ["work"]])
        #expect(p.todos.tagColors == ["work": "#34C759"])
    }

    @Test func cleanDropsDashesAtTheEnds() {
        let name = String(repeating: "a", count: Limits.todoTagNameMax - 1) + " x"
        #expect(TodoTags.clean(name) == String(repeating: "a", count: Limits.todoTagNameMax - 1))
        #expect(TodoTags.clean("---") == nil)
        #expect(TodoTags.clean("-a-") == "a")
    }
}
